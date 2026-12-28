# Quiet-Sun Template Builder

This directory contains IDL routines for constructing a frequency-dependent
quiet-Sun background template from RATAN-600 solar scans. The resulting
template is used by the `shablon` background-subtraction method in
[ratan-solardata-tools](../README.md).

## Principle of the method

Select RATAN-600 scans from dates close to the observation to be processed
and place the corresponding FITS files in the input directory. The scans
should be obtained at the same azimuth. The observation being processed
may also be included.

As active regions change their positions along the scans due to solar
rotation, the lower envelope of the calibrated profiles can be used to
estimate the quiet-Sun background. For each frequency and scan coordinate,
the minimum intensity across the input scans is taken. The resulting
envelope is then smoothed and adjusted using the input parameters.

## Files and example

- `qs_shablon.pro` — reads and calibrates the FITS scans, constructs the
  lower envelope, smooths it, saves the template and produces diagnostic plots.
- `asu_dyn_smooth_RATAN_combined.pro` — smoothing function and all of its
  required helper functions.
- `example_20111010/` — example for constructing a template for the
  observation of NOAA active region 11312 on 10 October 2011.

The example uses four observations at azimuth 0:

```text
quiet_sun_template/
├── README.md
├── qs_shablon.pro
├── asu_dyn_smooth_RATAN_combined.pro
└── example_20111010/
    ├── input_fits_az/
    │   ├── 20111001_130326_sun0_out.fits
    │   ├── 20111010_130044_sun0_out.fits
    │   ├── 20111021_125819_sun0_out.fits
    │   └── 20111022_125809_sun0_out.fits
    └── output/
        ├── 20111001_template_qs_sun.sav
        └── 20111001_template.png
```

## Requirements

- IDL 8.7 or later.
- The main `ratan-solardata-tools` processing routines in `ratan_v1_stage/`,
  including `spectr_plot_settings`, `spectr_ratan_fits_read`,
  `spectr_ratan_calibration` and `spu_legend`.
- The IDL Astronomy User's Library (`astron`) for `READFITS`, `MRDFITS`
  and `FXPAR`.

A full SolarSoft installation is not required.

## Running the example

Start a new IDL session and set the search path explicitly to avoid loading
older versions of RATAN processing routines from other directories.
The paths below are Windows examples; change `pkg` and `astron` to match
your installation.

```idl
pkg = 'C:\temp\ratan-solardata-tools'
astron = 'C:\ssw\gen\idl_libs\astron'
s = PATH_SEP(/SEARCH_PATH)

!PATH = EXPAND_PATH(pkg + '\ratan_v1_stage' + s + $
                   pkg + '\quiet_sun_template' + s + $
                   '+' + pkg + '\examples' + s + $
                   '+' + astron + s + '<IDL_DEFAULT>')
```

Construct the template using the example inputs:

```idl
input_dir = pkg + '\quiet_sun_template\example_20111010\input_fits_az\'
output_dir = pkg + '\quiet_sun_template\example_20111010\output\'

qs_shablon, input_dir, output_dir, $
    min_freq=3.0d, max_freq=18.25d, $
    method=1, slit_vert=0.4d, lim_edge=0.9d
```

The example uses smoothing method 1 with a vertical slit of 0.4 and a
downward-correction parameter of 0.9. Other smoothing parameters retain
their default values. The output directory is created if necessary.

All selected FITS filenames are printed in the IDL console. Only files
matching `*.fits` directly inside `input_dir` are used. The order of files
is determined by their filenames. When preparing a template for a different
observation, put only the selected input scans in the input directory and
adjust the frequency range and smoothing parameters as needed.

## Processing procedure

1. Read the FITS scans and frequency tables, select the requested frequency
   range and construct the union of the available frequency channels.
2. Calibrate each scan (the current implementation uses an intensity-based
   calibration at the available channel nearest 10.3 GHz and searches for
   the calibration point within 0.3 solar radii of the disk center).
3. Average the two calibrated polarization channels, treating the quiet Sun
   as unpolarized.
4. Interpolate the spatial profiles onto the coordinate grid of the first
   FITS file.
5. For each coordinate and frequency, find the minimum intensity across all
   observations containing that frequency.
6. Smooth the resulting lower envelope with
   `asu_dyn_smooth_RATAN_combined` and apply the requested downward and,
   optionally, symmetry corrections.

Different FITS files may contain different subsets of frequency channels.
No interpolation in frequency is performed during template construction.
Each template channel is calculated only from scans containing a matching
channel (within a tolerance of 10^-6 GHz). The program reports the number
of contributing scans for every frequency and warns when only one input scan
contains a given frequency. In that case there is no multi-day lower envelope
for that channel.

## Frequency selection

By default, all available frequencies are processed. Use `min_freq` and
`max_freq` to restrict the working range in GHz. The nearest available
channels determine the boundaries for each input FITS file.

```idl
qs_shablon, input_dir, output_dir, min_freq=3.0d, max_freq=18.25d
```

These settings determine the channels included in the SAV template,
independently of the selection of diagnostic plots. Bad channels in the
science observation can be excluded later by the main processing
configuration (`exclude_freq`).

## Smoothing parameters

All smoothing parameters are optional.

| Keyword | Default | Description |
| --- | ---: | --- |
| `method` | `1` | Local smoothing method: `1` or `2`. |
| `slit_vert` | `0.2` for method 1; `0.4` for method 2 | Vertical slit width as a fraction of the scan maximum. |
| `slit_horz` | `900` | Horizontal half-width of the smoothing window in arcsec. |
| `lim_top` | `0.8` | Relative intensity threshold used by the downward correction. |
| `lim_edge` | `0.9` | Controls the adjustment of the smoothed profile toward the lower envelope. |
| `down` | `1` | Number of downward-correction iterations; `0` disables the correction. |
| `symm` | off | If set, applies the symmetric-background correction during the correction iterations. |

Both smoothing methods use a local quadratic fit:

- Method 1 expands from the current point to adjacent points while their
  intensities remain within the permitted vertical tolerance, subject to the
  horizontal limit.
- Method 2 searches within the full horizontal window, selects the contiguous
  group of permitted points containing the current point and fits that group.

The smoothing parameters determine the shape of the estimated quiet-Sun
background. Inspect the lower envelope and smoothed curve before accepting
the result. If necessary, change the input observations or the smoothing
parameters and repeat the calculation.

For example, to test another set of parameters:

```idl
qs_shablon, input_dir, output_dir, $
    method=1, slit_vert=0.25, slit_horz=900, $
    lim_top=0.8, lim_edge=0.85, down=2, /symm
```

Use a separate output directory when comparing different parameter sets to
avoid overwriting the previous result. The smoothing settings are recorded
in the output SAV file.

## Diagnostic plots

By default, up to nine actual frequency channels distributed across the
processed frequency range are shown in a 3 × 3 figure. Plot selection
can be controlled independently in GHz:

```idl
qs_shablon, input_dir, output_dir, $
    min_freq=3.0d, max_freq=18.25d, $
    method=1, slit_vert=0.4d, lim_edge=0.9d, $
    plot_min_freq=3.0d, plot_max_freq=18.25d, plot_freq_step=1.0d
```

Requested plot frequencies are matched to the nearest available channels.
Each PNG contains no more than nine panels. If additional frequencies are
selected, multiple PNGs are written, for example
`20111001_template_01.png` and `20111001_template_02.png`.

Each panel shows:

- calibrated input scans — black;
- lower envelope — green;
- smoothed template — red.

The axes show scan coordinate in arcsec and flux density in Jy/arcsec.
The panel title gives the actual frequency and the number of contributing
scans. Check that the lower envelope removes active-region contributions
and that the smoothed template represents the desired background rather
than residual sources or instrumental artifacts.

## Output files

The date prefix is taken from the first eight characters of the first FITS
filename in alphabetical order, not necessarily from the observation for
which the template will subsequently be used. For the 2011-10-10 example,
the default outputs are `20111001_template_qs_sun.sav` and
`20111001_template.png`.

A custom SAV filename can be supplied with `template_file`:

```idl
qs_shablon, input_dir, output_dir, $
    min_freq=3.0d, max_freq=18.25d, $
    method=1, slit_vert=0.4d, lim_edge=0.9d, $
    template_file=output_dir + 'AR_11312_20111010_template_qs_sun.sav'
```

The SAV file contains:

| Variable | Contents |
| --- | --- |
| `shabl` | Smoothed quiet-Sun template with dimensions `[coordinate, 1, frequency]`. |
| `work_freqs_shabl` | Frequencies corresponding to the third dimension of `shabl`, in GHz. |
| `xr2` | Scan coordinate, in arcsec. |
| `name` | Full paths of all input FITS files used to construct the template. |
| `smoothing` | Smoothing method and parameter values. |
| `n_scans_per_freq` | Number of input scans used for every template frequency. |

All processed frequencies are saved, including those not shown in the
diagnostic PNGs.

## Using the template in the main package

After checking the template, copy the SAV file to
`examples/20111010/input/qs_shablon/` and name it
`AR_11312_20111010_template_qs_sun.sav`. Preserve the previous template if
you want to compare results.

In `examples/20111010/config_example20111010.pro`, specify the template
path and include `shablon` in the list of methods. To run this method alone:

```idl
cfg['qs_template_name'] = input_dir + sep + 'qs_shablon' + sep + $
    'AR_11312_20111010_template_qs_sun.sav'

cfg['use_methods'] = ['shablon']
```

See the [main package documentation](../README.md) for running the
processing pipeline.

## Authorship

The smoothing routines in `asu_dyn_smooth_RATAN_combined.pro` were developed
by Alexey G. Stupishin, Saint Petersburg State University (2021–2023). The
combined file packages the original helper routines together for distribution
with `ratan-solardata-tools`.
