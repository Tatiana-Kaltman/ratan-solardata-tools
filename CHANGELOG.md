# Changelog

## [1.0.0]

First release.

- FITS reading, working-frequency selection and channel exclusion.
- Absolute calibration of circular-polarization profiles.
- Quiet-Sun subtraction by linear interpolation (`lin_appr`).
- Active-region spectra and spatial profiles for the working frequencies.
- Integrated fluxes, with optional vertical antenna-pattern correction.
- Diagnostic and final plots.
- Reproducible example for NOAA AR 12723 on 30 September 2018.
- Russian user guide and configuration-file documentation.
- Standalone quiet-Sun template builder and its documentation.

### Limitations

The methods `shablon` and `stille_appr` are present but do not yet have
a validated end-to-end example included in the release.
