# phpstorm-swephp-plugin

Adds IDE support to PhpStorm for the official Swiss Ephemeris 3 PHP extension:

https://github.com/aloistr/swisseph3-php

The plugin provides code completion, constant definitions, function signatures
and support for the `Swisseph3\Context` class.

## Compatibility

- Swiss Ephemeris 3.02.00
- Swiss Ephemeris PHP extension 3.2.1
- PHP 8.6.1
- PhpStorm 2026.3

Earlier PhpStorm versions have not been tested.

## Installation

- Download the [plugin JAR](plugin/phpstorm-swephp-plugin.jar).
- Open PhpStorm and select Settings → Plugins.
- Select Install Plugin from Disk.
- Restart PhpStorm if required.

You will see the stub files under External Libraries.

### Remote Development

When using JetBrains Remote Development, install the plugin on the
backend by selecting:

Settings → Plugins → Install Plugin from Disk (on Backend)

Installation on the frontend is not required.

### Manual updates

Since PhpStorm 2026.3, plugins installed from disk may display a
"Cannot update plugin" warning.

This does not affect plugin functionality. To update the plugin,
download the latest JAR file and install it again from disk.

## Updates

Build the official Swiss Ephemeris PHP extension first.

To update the PHP stubs and generate the plugin:

```bash
tools/update-stubs.sh /path/to/swisseph3-php &&
tools/build-plugin.sh
```

Replace `/path/to/swisseph3-php` with the actual path to the
compiled PHP extension source directory.

The update script:

- Generates constants directly from the compiled PHP extension.
- Imports the original function and context stubs.
- Validates PHP syntax.
- Compares the API declarations against the compiled extension.
- Updates the plugin stubs only after successful validation.

The build script creates and validates the plugin JAR.

Update the version and release notes in `plugin/META-INF/plugin.xml`
when preparing a new release.

## Validation

The plugin stubs have been validated against Swiss Ephemeris 3.02.00
and PHP extension 3.2.1.

| Component | Validated declarations |
|---|---:|
| Constants | 325 |
| Global functions | 103 |
| Context methods | 76 |
| **Total** | **504** |

All API comparisons passed.

The plugin has been successfully tested with PhpStorm 2026.3
in both local and Remote Development environments.

## License

This plugin is licensed under the [Apache License 2.0](LICENSE).

The PHP stubs are based on the official Swiss Ephemeris 3 PHP
extension maintained by Astrodienst.

Astrodienst granted permission on December 20, 2026, to make
the PHP stubs and their generated derivatives additionally
available under the Apache License 2.0.

The licensing of the Swiss Ephemeris library and its PHP
extension remains unchanged.

This plugin contains no Swiss Ephemeris calculation code.