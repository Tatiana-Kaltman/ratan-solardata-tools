;+
; NAME:
;   config_example20180930
;
; PURPOSE:
;   Fully specified example configuration for one RATAN-600 FITS scan
;   (one azimuth). Copy this file, rename the function, and edit the values.
;
; USAGE:
;   .compile spectr_ratan_default_config
;   .compile config_example20180930
;   cfg = config_example20180930(pkg)
;   spectr_ratan_caller, cfg
;-

function config_example20180930, pkg

  sep = PATH_SEP()
  example_dir = FILE_EXPAND_PATH(pkg) + sep + 'examples' + sep + '20180930'

  input_dir  = example_dir + sep + 'input'
  output_dir = example_dir + sep + 'output'

  cfg = spectr_ratan_default_config()
  cfg['input_file'] = input_dir + sep + '20180930_120339_sun+0_out.fits'

  ; Used only if 'stille_appr' is included in use_methods.
  cfg['fitstille'] = input_dir + sep +  'quiet_sun_reference.fits'

  ; Used only if 'shablon' is included in use_methods.
  ; The template is created separately with qs_shablon.pro.
  cfg['qs_template_name'] = input_dir + sep + 'template_qs_sun.sav'
  cfg['outdir'] = output_dir

    ; Optional label used only in output names and plot titles.
    ; It may be left as an empty string.
    cfg['ar'] = '12723'

    ; -------------------------------------------------------------------------
    ; Active-region interval along the RATAN scan [arcsec]
    ; -------------------------------------------------------------------------
    ; These two values define which part of the scan is attributed to the
    ; active region. They affect quiet-Sun subtraction, extracted spectra/scans,
    ; and the integrated total flux. They should be selected during the
    ; preparation stage by comparing RATAN scans with solar images.
    cfg['x_from'] = -100.0d
    cfg['x_to']   =  500.0d

    ; -------------------------------------------------------------------------
    ; Active-region position on the solar disk [arcsec]
    ; -------------------------------------------------------------------------
    ; Used only for the vertical antenna-pattern correction of the total flux.
    ; If either coordinate is left undefined (NaN), the correction is skipped
    ; and the pipeline writes/plots the uncorrected total flux with a warning.
    cfg['xpoi'] =  246.0d
    cfg['ypoi'] = -240.0d

   ; -------------------------------------------------------------------------
    ; Working frequency range [GHz]
    ; -------------------------------------------------------------------------
    ; The nearest available FITS channels to these values are used.
    cfg['min_freq'] = 3.0d
    cfg['max_freq'] = 14.5d

    ; Frequencies to exclude from all processing [GHz].
    ; The nearest available FITS channel is removed for each listed frequency.
    ; Use [] to keep all frequencies.
    cfg['exclude_freq'] = [14.25d]
    ; -------------------------------------------------------------------------
    ; Calibration
    ; -------------------------------------------------------------------------
    ; Reference frequency used to locate the quiet calibration point.
    ; The nearest available frequency channel is used.
    cfg['cal_freq'] = 10.21d

    ; Half-width, in solar radii, of the central interval searched for the
    ; quiet calibration point. Check the result on the calibration diagnostic.
    cfg['otzentra'] = 0.15d

    ; -------------------------------------------------------------------------
    ; Selection of spatial positions for output spectra
    ; -------------------------------------------------------------------------
    ; Frequency [GHz] whose scan is used to locate the active-region maximum.
    ; If set to 0, the central frequency of the working range is used.
    ; The selected channel and positions must be checked on the base-point plot.
    cfg['max_val_freq'] = 5.25d

    ; Number of spectra to extract around the maximum.
    ; Use an integer (for example 1, 5, 10) or the string 'all' to write spectra
    ; for every scan sample inside [x_from, x_to].
    cfg['num_selected_pos'] = 10L

    ; Spacing between selected spectrum positions, in scan samples.
    ; Default is 1. Values around 5 are often useful when several separated
    ; positions are desired. Ignored when num_selected_pos = 1 or 'all'.
    cfg['sel_pos_step'] = 5L

    ; -------------------------------------------------------------------------
    ; Frequencies shown in multi-frequency plots [GHz]
    ; -------------------------------------------------------------------------
    ; Choose one of the following two modes. Full spatial scans are always
    ; written for every working channel, independently of this plot selection.
    ;
    ; Mode 1: explicit list. The nearest available channels are displayed.
    cfg['plot_freqs'] = [3.28d, 4.031d, 5.25d, 6.09d, 6.75d, $ 
                         8.25d, 9.75d, 11.25d, 12.75d]
    ;
    ; Mode 2: leave plot_freqs empty and specify first, last, and step.
    ; With step <= 0, up to 9 channels are selected automatically.
    ; cfg['plot_freqs'] = []
    cfg['plot_min_freq'] = 3.0d
    cfg['plot_max_freq'] = 18.0d
    cfg['plot_freq_step'] = 0.0d

    ; -------------------------------------------------------------------------
    ; Quiet-Sun subtraction
    ; -------------------------------------------------------------------------
    ; One or several methods can be processed in one run. ['lin_appr', 'shablon', 'stille_appr']
    cfg['use_methods'] = ['lin_appr']

    ; -------------------------------------------------------------------------
    ; Diagnostic and final plots
    ; -------------------------------------------------------------------------
    ; 1: create calibration, quiet-Sun/residual, and base-point diagnostics.
    ; 0: create only the standard final plots.
    cfg['diagnostic_plots'] = 1B

    ; X range [arcsec] used only for diagnostic plots.
    ; It is independent of the physical active-region interval x_from/x_to.
    cfg['plot_xrange'] = [-200.0d, 700.0d]
   
    return, cfg
end
