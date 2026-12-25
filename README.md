# RATAN Solar Data Tools

IDL tools for processing RATAN-600 solar radio observations.

The package reads RATAN-600 FITS scans, selects working frequency channels,
calibrates the data, subtracts the quiet-Sun background, and produces
active-region spectra, spatial profiles, integrated fluxes and diagnostic plots.

## Current status

This is a private review draft of the planned first release (v1.0).
The tested quiet-Sun subtraction method is `lin_appr`: the quiet-Sun
background is approximated by a linear interpolation between the user-selected
active-region boundaries.

The source code also contains the experimental methods `stille_appr`
and `shablon`, and tools for constructing quiet-Sun templates.
These are retained for further development and are not part of the
tested functionality of v1.0.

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
├── quiet_sun_template/      Experimental quiet-Sun template tools
├── examples/20180930/
│   ├── config_example20180930.pro
│   ├── input/               Example FITS file
│   └── output/              Example data tables and plots
├── README.md
└── ratan_solardata_tools_description_ru.pdf
```

## Documentation

- [Russian description (draft)](ratan_solardata_tools_description_ru.pdf).
  Some parameter names and illustrations in this document still need updating.
- The example configuration includes comments explaining the processing options.
- [Template-builder documentation](quiet_sun_template/README.md)
  (for future development).

## Authorship and license

Authorship, citation information, licensing and permission to redistribute
the example observational data are to be agreed by the authors before
public release. No public distribution license has been selected yet.
