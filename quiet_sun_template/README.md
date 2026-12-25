# Quiet-Sun Template Builder

This directory contains IDL routines for constructing a RATAN-600 quiet-Sun
template from a manually selected set of quiet-Sun FITS scans.

The template is intended for use by the `shablon` quiet-Sun subtraction method
in `ratan-solardata-tools`. Selection of suitable input observations is not
automatic: the user should choose scans without significant solar activity and
inspect the diagnostic plots before using the resulting template.

## Files

- `qs_shablon.pro` — reads and calibrates the FITS scans, constructs the
  frequency-dependent quiet-Sun template, saves it, and produces diagnostic
  plots.
- `asu_dyn_smooth_RATAN_combined.pro` — contains the public smoothing function
  `asu_dyn_smooth_RATAN_combined` and all helper functions required by it.

Place both files in:

```text
quiet_sun_template/
```

The directory should also contain this file as `README.md`.

## Requirements

- IDL 8.7 or later.
- The main `ratan-solardata-tools` package, including:
  `spectr_plot_settings`, `spectr_ratan_fits_read`,
  `spectr_ratan_calibration`, and `spu_legend`.
- The IDL Astronomy User's Library for `READFITS`, `MRDFITS`, and `FXPAR`.

If the package root is added to `!PATH` recursively, the routines in
`quiet_sun_template` are found automatically:

```idl
pkg = 'C:\temp\ratan-solardata-tools'
astron = 'C:\ssw\gen\idl_libs\astron'

!PATH = EXPAND_PATH('+' + pkg + PATH_SEP(/SEARCH_PATH) + $
  '+' + astron + PATH_SEP(/SEARCH_PATH) + $
  '<IDL_DEFAULT>')
```

## Basic use

```idl
input_dir = 'C:\DATA_ARCHIV\RATAN_fits\2024\04\26\'
output_dir = 'C:\temp\ratan-solardata-tools\output\test_shablon_out\'

qs_shablon, input_dir, output_dir
```

All FITS filenames selected from `input_dir` are printed in the IDL console.
Only files matching `*.fits` directly inside that directory are used.

## Processing procedure

For every input FITS file, `qs_shablon`:

1. Reads the RATAN scan and frequency table.
2. Selects the requested frequency range and calibrates the data.
3. Averages the two calibrated polarization channels.
4. Interpolates the spatial profile onto the coordinate grid of the first FITS
   file.
5. Constructs the union of frequency channels found in the input files.
6. At every coordinate and frequency, takes the minimum value across all scans
   containing that frequency.
7. Smooths the resulting lower envelope with
   `asu_dyn_smooth_RATAN_combined`.

Different FITS files may contain different subsets of frequency channels. No
interpolation in frequency is performed. Each template channel is calculated
only from scans containing a matching channel. The program reports the number
of contributing scans for every frequency and prints a warning when a frequency
is present in only one FITS file.

## Frequency selection

By default, all available frequencies are processed. The processing range can
be restricted in GHz:

```idl
qs_shablon, input_dir, output_dir, min_freq=3.0, max_freq=18.0
```

`min_freq` and `max_freq` determine which frequencies are included in the SAV
template. They are independent of the plotting keywords described below.

## Smoothing parameters

All smoothing parameters are optional.

| Keyword | Default | Description |
| --- | ---: | --- |
| `method` | `1` | Local smoothing method: `1` or `2`. |
| `slit_vert` | `0.2` for method 1; `0.4` for method 2 | Vertical intensity tolerance as a fraction of the scan maximum. |
| `slit_horz` | `900` | Maximum horizontal smoothing scale in arcsec. |
| `lim_top` | `0.8` | Relative intensity threshold used by the downward correction. |
| `lim_edge` | `0.9` | Controls adjustment of the smoothed curve toward the lower envelope. |
| `down` | `1` | Number of downward-correction iterations; `0` disables this correction. |
| `symm` | off | If set, applies the symmetric-background correction. |

Example:

```idl
qs_shablon, input_dir, output_dir, $
    method=1, slit_vert=0.25, slit_horz=900, $
    lim_top=0.8, lim_edge=0.85, down=2, /symm
```

Both smoothing methods use a local quadratic fit:

- Method 1 expands from the current point to adjacent points while their
  intensities remain within the permitted vertical tolerance, subject to the
  horizontal limit.
- Method 2 searches within the full horizontal window, selects the contiguous
  group of permitted points containing the current point, and fits that group.

The parameters are stored in the output SAV file in the string variable
`smoothing`.

## Diagnostic plots

By default, up to nine actual frequency channels distributed across the full
processed frequency range are shown in a `3 x 3` figure. Plot selection can be
controlled independently in GHz:

```idl
qs_shablon, input_dir, output_dir, $
    plot_min_freq=3.0, plot_max_freq=18.0, plot_freq_step=1.0
```

Requested plot frequencies are matched to the nearest available channels.
Each PNG contains no more than nine panels. If more channels are selected,
several files are created, for example:

```text
20240426_template_01.png
20240426_template_02.png
```

With one page, the output name is:

```text
20240426_template.png
```

Each panel shows:

- input calibrated scans — black;
- the lower envelope — green;
- the smoothed template — red;
- the actual frequency and the number of contributing scans.

The horizontal coordinate is in arcsec and the vertical scale is in
Jy/arcsec. Axis ranges include all finite values plotted in the corresponding
panel.

The user should inspect these plots before accepting the template. If the red
curve does not adequately represent the quiet-Sun background, remove unsuitable
FITS files or adjust the smoothing parameters and run `qs_shablon` again.

## Output files

The date prefix is taken from the first eight characters of the first FITS
filename in alphabetical order. For an input file such as
`20240426_135022_sun-24_out.fits`, the default outputs are:

```text
20240426_template_qs_sun.sav
20240426_template.png
```

A custom SAV filename can be supplied with `template_file`:

```idl
qs_shablon, input_dir, output_dir, $
    template_file='C:\templates\my_quiet_sun_template.sav'
```

The SAV file contains:

| Variable | Contents |
| --- | --- |
| `shabl` | Smoothed quiet-Sun template with dimensions `[coordinate, 1, frequency]`. |
| `work_freqs_shabl` | Frequencies corresponding to the third dimension of `shabl`, in GHz. |
| `xr2` | Scan coordinate, in arcsec. |
| `name` | Full paths of all input FITS files. |
| `smoothing` | Smoothing method and parameter values. |
| `n_scans_per_freq` | Number of input scans used for every template frequency. |

All processed frequencies are saved in the SAV file, including frequencies not
shown in the diagnostic PNG files.

## Authorship

The smoothing routines in `asu_dyn_smooth_RATAN_combined.pro` were developed by
Alexey G. Stupishin, Saint Petersburg State University (2021–2023). The
combined file packages the original helper routines together for distribution
with `ratan-solardata-tools`.
