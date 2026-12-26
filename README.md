# RATAN Solar Data Tools

IDL tools for processing RATAN-600 solar radio observations.

The package reads RATAN-600 FITS scans, selects working frequency channels,
calibrates the data, subtracts the quiet-Sun background, and produces
active-region spectra, spatial profiles, integrated fluxes and diagnostic plots.

## Version 1.0.0

The default and tested end-to-end quiet-Sun subtraction method is `lin_appr`:
the quiet-Sun background is approximated by a linear interpolation between
the user-selected active-region boundaries.

The repository also includes the standalone quiet-Sun template builder
(`quiet_sun_template/`). The additional background subtraction methods
`shablon` and `stille_appr` are available in the code, but no validated
end-to-end example using them is included in this release.

See [CHANGELOG.md](CHANGELOG.md) for the version history.

## Requirements

- IDL (tested with IDL 8.7).
- IDL Astronomy User's Library (`astron`), including `READFITS`, `MRDFITS`
  and `FXPAR`.

A full SolarSoft installation is not required.

## Quick start

Download or clone the repository. In a new IDL session, set the paths to the
package and the Astronomy User's Library. The following example uses Windows
paths; adjust them to your installation.

```idl
pkg = 'C:\temp\ratan-solardata-tools'
astron = 'C:\ssw\gen\idl_libs\astron'

!PATH = EXPAND_PATH('+' + pkg + PATH_SEP(/SEARCH_PATH) + $
  '+' + astron + PATH_SEP(/SEARCH_PATH) + '<IDL_DEFAULT>')

cfg = config_example20180930(pkg)
spectr_ratan_caller, cfg
```

All observation-dependent processing parameters are stored in the
configuration file. To process a different observation, copy and rename
the example configuration file and function, then edit the input file,
output directory, active-region boundaries and any other required settings.

## Example: 30 September 2018

The directory [examples/20180930/](examples/20180930/) contains:

- [Configuration](examples/20180930/config_example20180930.pro).
- [Input FITS data](examples/20180930/input/).
- [Example outputs](examples/20180930/output/), regenerated on 25 December 2026.

The example processes NOAA active region 12723 at 09:03:39 UT with the
`lin_appr` method. It selects 65 working frequency channels and saves
spectra at 10 scan positions, spatial profiles over the selected active-region
interval for all working frequencies, integrated fluxes and diagnostic plots.

No additional quiet-Sun reference file or template is required for this method.

## Repository structure

```text
ratan-solardata-tools/
├── ratan_v1_stage/          Main IDL processing routines
├── quiet_sun_template/      Standalone quiet-Sun template tools
├── examples/20180930/
│   ├── config_example20180930.pro
│   ├── input/               Example FITS file
│   └── output/              Example data tables and plots
├── README.md
├── VERSION
├── CHANGELOG.md
├── LICENSE
├── THIRD_PARTY_NOTICES.md
├── CITATION.cff
└── ratan_solardata_tools_description_ru.pdf
```

## Documentation

- [Russian user guide](ratan_solardata_tools_description_ru.pdf).
- The example configuration includes comments explaining the processing options.
- [Template-builder documentation](quiet_sun_template/README.md).

## Authors

- Tatiana Kaltman
- Alexey G. Stupishin

## How to cite

If you use the software in your research, please cite the version used.
The recommended citation is provided in [CITATION.cff](CITATION.cff)
and is available via GitHub's “Cite this repository” feature.

Kaltman, T., & Stupishin, A. G. (2026). *RATAN Solar Data Tools*
(version 1.0.0) [Computer software].
https://github.com/Tatiana-Kaltman/ratan-solardata-tools

A persistent DOI will be added when this release is archived.

## License and data

The original software and documentation are released under the
[MIT License](LICENSE). Third-party code retains its original license
and attribution; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

The example FITS file contains RATAN-600 solar observations and is included
for reproducibility of the example. The data source is the
[RATAN-600 solar data archive](http://spbf.sao.ru/data/ratan/).
Please acknowledge the data source when using the observations.
The software license does not grant rights to the observational data
or to external dependencies.
