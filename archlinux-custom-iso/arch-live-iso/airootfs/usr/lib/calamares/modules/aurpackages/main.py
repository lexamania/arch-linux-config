import re

import libcalamares


AUR_MARKER = "aur:"
PACKAGE_NAME = re.compile(r"^[A-Za-z0-9][A-Za-z0-9@._+-]*$")
INSTALLER = "/usr/local/bin/archlinux-install-aur"


def _convert_package(package):
    if not isinstance(package, str) or not package.startswith(AUR_MARKER):
        return package, False

    package_name = package[len(AUR_MARKER):]
    if not PACKAGE_NAME.fullmatch(package_name):
        raise ValueError("Invalid AUR package base: {!r}".format(package_name))

    return {
        "package": "base",
        "pre-script": "{} {}".format(INSTALLER, package_name),
        "post-script": "",
    }, True


def run():
    storage = libcalamares.globalstorage
    if not storage.contains("packageOperations"):
        return None

    operations = storage.value("packageOperations")
    if not isinstance(operations, list):
        return "External package selection error", "Calamares returned an invalid package operation list."

    converted = False
    updated_operations = []
    try:
        for operation in operations:
            if not isinstance(operation, dict):
                return "External package selection error", "Calamares returned an invalid package operation."

            updated_operation = dict(operation)
            for operation_name in ("install", "try_install"):
                if operation_name not in updated_operation:
                    continue
                packages = updated_operation[operation_name]
                if not isinstance(packages, list):
                    return "External package selection error", "Calamares returned an invalid package list."
                updated_packages = []
                for package in packages:
                    package, was_converted = _convert_package(package)
                    updated_packages.append(package)
                    converted = converted or was_converted
                updated_operation[operation_name] = updated_packages
            updated_operations.append(updated_operation)
    except ValueError as error:
        return "External package selection error", str(error)

    if converted:
        storage.insert("packageOperations", updated_operations)
        libcalamares.utils.debug("Converted selected AUR package entries for unprivileged builds.")

    return None
