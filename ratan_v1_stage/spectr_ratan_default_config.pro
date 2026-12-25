;+
; NAME:
;   spectr_ratan_default_config
;
; PURPOSE:
;   Return default configuration values for the RATAN-600 spectra/scans pipeline.
;
; NOTES:
;   User configuration files should start from this function and override only
;   the parameters that need to be changed. Parameters that cannot be chosen
;   safely from a universal default are initialized as NaN or an empty string
;   and are validated by spectr_ratan_caller.pro.
;-
function spectr_ratan_default_config

    cfg = hash()

    ; Input / output.
    cfg['input_file'] = ''
    cfg['outdir'] = 'output'
    cfg['ar'] = ''                         ; Optional label used only in file/plot titles.

    ; Active-region interval along the RATAN scan [arcsec]. Required.
    cfg['x_from'] = !values.d_nan
    cfg['x_to']   = !values.d_nan

    ; Active-region coordinates on the solar disk [arcsec].
    ; If either value is missing, the vertical antenna-pattern correction is skipped.
    cfg['xpoi'] = !values.d_nan
    cfg['ypoi'] = !values.d_nan

    ; Spatial shift of the RATAN scan [samples].
    cfg['shift'] = 0.0d

    ; Working frequency range [GHz]. 0 ... 1e6 means: use the full FITS range.
    cfg['min_freq'] = 0.0d
    cfg['max_freq'] = 1.0d6
    
    ; Frequencies to exclude from all processing [GHz].
    ; The nearest available FITS channel is removed for each listed frequency.
     cfg['exclude_freq'] = []
    
    ; Calibration. The current v1 implementation uses Stokes I internally.
    cfg['cal_freq'] = 10.0d                ; Reference frequency [GHz]; nearest channel is used.
    cfg['otzentra'] = 0.15d                ; Search half-width around disk center [R_sun].

    ; Spectrum-position selection.
    ; max_val_freq <= 0 means: use the central channel of the working frequency range.
    cfg['max_val_freq'] = 0.0d
    cfg['num_selected_pos'] = 1L           ; Integer number of positions, or string 'all'.
    cfg['sel_pos_step'] = 1L               ; Position spacing in scan samples.

    ; Quiet-Sun subtraction.
    cfg['use_methods'] = ['lin_appr']       ; 'lin_appr', 'stille_appr', and/or 'shablon'.
    cfg['fitstille'] = ''                   ; Required only for 'stille_appr'.
    cfg['qs_template_name'] = ''            ; Required only for 'shablon'.

    ; Plotting and diagnostics.
    cfg['diagnostic_plots'] = 1B            ; 1 = create diagnostic plots, 0 = standard plots only.
    cfg['plot_xrange'] = [!values.d_nan, !values.d_nan] ; Default: [x_from, x_to].
    ; Optional explicit list of frequencies shown in multi-frequency plots.
    ; A non-empty list takes priority over plot_min_freq/max_freq/freq_step.
    cfg['plot_freqs'] = []
    cfg['plot_min_freq'] = 3.0d             ; Plotting only: lower frequency limit [GHz].
    cfg['plot_max_freq'] = 18.0d            ; Plotting only: upper frequency limit [GHz].
    ; <= 0: automatically choose up to 9 channels. A positive value is the
    ; requested frequency step; more than 9 panels are split across PNG pages.
    cfg['plot_freq_step'] = 0.0d

    return, cfg
end
