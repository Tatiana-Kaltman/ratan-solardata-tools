;+
; NAME:
;   spectr_ratan_default_config
;
; PURPOSE:
;   Return default configuration values for the RATAN-600 spectra/scans pipeline.
;
; NOTES:
;   This function defines the common defaults. To process an observation,
;   copy and edit an example configuration rather than modifying this file.
;   Required observation-specific values are initialized as NaN or empty
;   strings and are checked by spectr_ratan_caller.pro.
;-

function spectr_ratan_default_config

    cfg = hash()

    ; -------------------------------------------------------------------------
    ; Input / output
    ; -------------------------------------------------------------------------
    ; FITS file containing the observation to be processed (required).
    cfg['input_file'] = ''

    ; Reference FITS file from a day without active regions. Required only
    ; when 'stille_appr' is included in use_methods.
    cfg['fitstille'] = ''

    ; Quiet-Sun template SAV file, created separately with qs_shablon.pro.
    ; Required only when 'shablon' is included in use_methods.
    cfg['qs_template_name'] = ''

    ; Output directory for data files and plots.
    cfg['outdir'] = 'output'

    ; Optional active-region label used only in output names and plot titles.
    ; It may be left as an empty string.
    cfg['ar'] = ''

    ; -------------------------------------------------------------------------
    ; Active-region interval along the RATAN scan [arcsec]
    ; -------------------------------------------------------------------------
    ; Required. These two values define the part of the scan attributed to
    ; the active region, affecting quiet-Sun subtraction, spectra, spatial
    ; profiles and integrated flux. Choose the boundaries during the
    ; preparation stage by inspecting RATAN scans and, if needed, solar images.
    cfg['x_from'] = !values.d_nan
    cfg['x_to'] = !values.d_nan

    ; -------------------------------------------------------------------------
    ; Active-region position on the solar disk [arcsec]
    ; -------------------------------------------------------------------------
    ; Used for the vertical antenna-pattern correction of integrated flux.
    ; If either coordinate is undefined (NaN), the correction is skipped
    ; and the uncorrected integrated flux is retained.
    cfg['xpoi'] = !values.d_nan
    cfg['ypoi'] = !values.d_nan

    ; Additional shift of the scan coordinate grid, in scan samples.
    cfg['shift'] = 0.0d

    ; -------------------------------------------------------------------------
    ; Working frequency range [GHz]
    ; -------------------------------------------------------------------------
    ; The nearest available FITS channels to these values are used.
    ; Use 0.0 and 1.0e6 to include the full available frequency range.
    cfg['min_freq'] = 0.0d
    cfg['max_freq'] = 1.0d6

    ; Frequencies to exclude from all processing [GHz].
    ; Each listed value within the working range removes the nearest channel.
    ; Use [] to keep all frequencies.
    cfg['exclude_freq'] = []

    ; -------------------------------------------------------------------------
    ; Calibration
    ; -------------------------------------------------------------------------
    ; Reference frequency [GHz] for locating the quiet calibration point
    ; using total intensity (R + L). The nearest available channel is used.
    cfg['cal_freq'] = 10.0d

    ; Half-width, in solar radii, of the central interval searched for the
    ; quiet calibration point. Check its position on the calibration plot.
    cfg['otzentra'] = 0.15d

    ; -------------------------------------------------------------------------
    ; Selection of spatial positions for output spectra
    ; -------------------------------------------------------------------------
    ; Reference frequency [GHz] for locating the active-region maximum.
    ; If <= 0, the central channel of the working range is used.
    ; Check the selected frequency and positions on the base-point plot.
    cfg['max_val_freq'] = 0.0d

    ; Number of spectra to extract around the maximum.
    ; Use an integer (e.g. 1, 5, 10) or the string 'all' for every scan
    ; sample inside [x_from, x_to].
    cfg['num_selected_pos'] = 1L

    ; Spacing between the selected spectrum positions, in scan samples.
    ; Ignored when num_selected_pos is 1 or 'all'.
    cfg['sel_pos_step'] = 1L

    ; -------------------------------------------------------------------------
    ; Frequencies shown in plots [GHz]
    ; -------------------------------------------------------------------------
    ; Explicit list of frequencies for spatial-scan and diagnostic panels.
    ; Requested frequencies are matched to the nearest available channels.
    ; Leave [] to select channels from the plotting range below.
    ; The numerical spatial profiles always include all working frequencies.
    cfg['plot_freqs'] = []

    ; Frequency range for spectra and integrated-flux plots. Also used for
    ; automatic panel selection if plot_freqs is empty.
    cfg['plot_min_freq'] = 3.0d
    cfg['plot_max_freq'] = 18.0d

    ; Frequency step for panel selection when plot_freqs is empty.
    ; With step <= 0, up to 9 available channels are selected automatically.
    ; A positive step may produce multi-page diagnostic figures.
    cfg['plot_freq_step'] = 0.0d

    ; -------------------------------------------------------------------------
    ; Quiet-Sun subtraction
    ; -------------------------------------------------------------------------
    ; One or more methods can be selected:
    ; 'lin_appr', 'stille_appr', 'shablon'.
    cfg['use_methods'] = ['lin_appr']

    ; -------------------------------------------------------------------------
    ; Diagnostic and final plots
    ; -------------------------------------------------------------------------
    ; 1: create calibration, quiet-Sun/residual and base-point diagnostics.
    ; 0: create only the standard final plots.
    cfg['diagnostic_plots'] = 1B

    ; Spatial range for diagnostics [arcsec]. Undefined values (NaN) mean
    ; [x_from, x_to]. This setting does not change the active-region interval.
    cfg['plot_xrange'] = [!values.d_nan, !values.d_nan]

    return, cfg
end
