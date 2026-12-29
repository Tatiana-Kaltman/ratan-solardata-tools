# RATAN Solar Data Tools

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25743199.svg)](https://doi.org/10.5281/zenodo.25743199)

IDL tools for the analysis of solar active regions using multi-frequency radio scans from RATAN-600.

The package reads RATAN-600 FITS scans, selects working frequency channels,
calibrates the data, subtracts the quiet-Sun background, and extracts spectra,
spatial profiles and integrated fluxes of a selected active region in both
circular polarizations. An optional correction for the vertical antenna
pattern is applied to the integrated flux.

## Quiet-Sun subtraction methods

| Method | Description | Additional input |
| --- | --- | --- |
| `lin_appr` | Linear approximation of the quiet-Sun background between the active-region boundaries. | None |
| `stille_appr` | Parabolic approximation based on a reference scan from a day without active regions on the visible solar disk. | Reference FITS file (`fitstille`) |
| `shablon` | Background estimation using a frequency-dependent template constructed from scans on nearby dates. | Template SAV file (`qs_template_name`) |

For `stille_appr`, a reference observation at the same azimuth and with a
similar scan profile is preferable. The closest available reference frequency
is used for each working channel. For `shablon`, the template is constructed
from the lower envelope of scans obtained on nearby dates, taking advantage
of the changing positions of active regions due to solar rotation.

The methods to run are selected in the configuration file (`use_methods`).
One or more methods can be run for the same observation.

## Requirements

- IDL 8.7 or a compatible version.
- IDL Astronomy User's Library (`astron`), including `READFITS`, `MRDFITS`
  and `FXPAR`.

A full SolarSoft installation is not required.

## Quick start

Download or clone the repository. Open a new IDL session and set the paths
for the package and the Astronomy User's Library. Adjust the Windows paths
below to match your installation.

```idl
pkg = 'C:\temp\ratan-solardata-tools'
astron = 'C:\ssw\gen\idl_libs\astron'
s = PATH_SEP(/SEARCH_PATH)

!PATH = EXPAND_PATH(pkg + '\ratan_v1_stage' + s + $
                   pkg + '\quiet_sun_template' + s + $
                   '+' + pkg + '\examples' + s + $
                   '+' + astron + s + '<IDL_DEFAULT>')

.compile spectr_ratan_default_config
.compile config_example20111010
cfg = config_example20111010(pkg)
spectr_ratan_caller, cfg
```

All observation-specific processing parameters are stored in the configuration
file. To process another observation, copy the example configuration, rename
both the file and the function, and edit the input path, output directory,
active-region boundaries (`x_from`, `x_to`), working frequencies and other
relevant settings. Specify the additional input files if the selected
quiet-Sun subtraction method requires them.

## Example: NOAA AR 11312, 10 October 2011

The example processes an observation at 09:00:44 UT (azimuth 0) using all three
quiet-Sun subtraction methods. The active-region interval along the scan is
from -400 to -120 arcsec.

- [Configuration file](examples/20111010/config_example20111010.pro)
- [Input observation, reference scan and template](examples/20111010/input/)
- [Example outputs](examples/20111010/output/)

The output files contain active-region spectra at selected scan positions,
spatial profiles for all working frequency channels, integrated fluxes and
PNG figures. The numerical results are stored in DAT files. Results from
different quiet-Sun subtraction methods are saved separately.

## Quiet-Sun template builder

The `quiet_sun_template/` directory contains the separate IDL procedure
`qs_shablon.pro` and the smoothing routine used to construct the template
for the `shablon` method. The included example uses four observations from
October 2011.

See the [template builder README](quiet_sun_template/README.md) for the
input directory structure, commands, smoothing parameters and output files.

## Repository structure

```text
ratan-solardata-tools/
├── ratan_v1_stage/                Main IDL processing routines
├── examples/20111010/
│   ├── config_example20111010.pro
│   ├── input/
│   │   ├── 20111010_130044_sun0_out.fits
│   │   ├── stille/
│   │   └── qs_shablon/
│   └── output/
├── quiet_sun_template/
│   ├── README.md
│   ├── qs_shablon.pro
│   ├── asu_dyn_smooth_RATAN_combined.pro
│   └── example_20111010/
│       ├── input_fits_az/
│       └── output/
├── ratan_solardata_tools_description_ru.pdf
├── README.md
├── VERSION
├── CHANGELOG.md
├── LICENSE
├── THIRD_PARTY_NOTICES.md
└── CITATION.cff
```

## Documentation

- [User guide (Russian, PDF)](ratan_solardata_tools_description_ru.pdf):
  configuration parameters, processing algorithms and output file formats.
- [Version history](CHANGELOG.md).

## Authors

- Tatiana Kaltman
- Alexey G. Stupishin

## How to cite

If you use the software in your research, please cite the version used.
The recommended citation is provided in [CITATION.cff](CITATION.cff).

Kaltman, T., & Stupishin, A. G. (2026). *RATAN Solar Data Tools*
(version 1.0.0) [Computer software].
https://github.com/Tatiana-Kaltman/ratan-solardata-tools

## License and data

The original software and documentation are released under the
[MIT License](LICENSE). Third-party code retains its original license
and attribution; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

The example FITS files contain RATAN-600 solar observations and are included
for reproducibility. The data source is the
[RATAN-600 solar data archive](http://spbf.sao.ru/data/ratan/).
Please acknowledge the data source when using the observations.
The software license does not grant rights to observational data or external
dependencies.
