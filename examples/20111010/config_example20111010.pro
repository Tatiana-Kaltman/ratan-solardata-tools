;+
; NAME:
;   config_example20111010
;
; PURPOSE:
;   Fully specified example configuration for one RATAN-600 FITS scan
;   (one azimuth). Copy this file, rename the function, and edit the values.
;   
; USAGE:
;   pkg = 'C:\temp\ratan-solardata-tools'
;   astron = 'C:\ssw\gen\idl_libs\astron'
;   !PATH = EXPAND_PATH('+' + pkg + PATH_SEP(/SEARCH_PATH) + $
;     '+' + astron + PATH_SEP(/SEARCH_PATH) + '<IDL_DEFAULT>')
;
;   .compile spectr_ratan_default_config
;   .compile config_example20111010
;   cfg = config_example20111010(pkg)
;   spectr_ratan_caller, cfg
;-------------------------------------------------------------------


function config_example20111010, pkg

  sep = PATH_SEP()
  example_dir = FILE_EXPAND_PATH(pkg) + sep + 'examples' + sep + '20111010'

  input_dir  = example_dir + sep + 'input'
  output_dir = example_dir + sep + 'output'

  cfg = spectr_ratan_default_config()
  cfg['input_file'] = input_dir + sep + '20111010_130044_sun0_out.fits'

  ; Used only if 'stille_appr' is included in use_methods.
  cfg['fitstille'] = input_dir + sep + 'stille' + sep + '20200322_122024_sun+0_out.fits'
  
  ;  qs_shablon used only if 'shablon' is included in use_methods.
  ; The template is created separately with qs_shablon.pro.
  cfg['qs_template_name'] = input_dir + sep + 'qs_shablon' + sep + '20111001_template_qs_sun.sav'
  
  
  cfg['outdir'] = output_dir

    ; Optional label used only in output names and plot titles.
    ; It may be left as an empty string.
    cfg['ar'] = '11312'

    ; -------------------------------------------------------------------------
    ; Active-region interval along the RATAN scan [arcsec]
    ; -------------------------------------------------------------------------
    ; These two values define which part of the scan is attributed to the
    ; active region. They affect quiet-Sun subtraction, extracted spectra/scans,
    ; and the integrated total flux. They should be selected during the
    ; preparation stage by comparing RATAN scans with solar images.
    cfg['x_from'] = -400.0d
    cfg['x_to']   = -120.0d

    ; -------------------------------------------------------------------------
    ; Active-region position on the solar disk [arcsec]
    ; -------------------------------------------------------------------------
    ; Used only for the vertical antenna-pattern correction of the total flux.
    ; If either coordinate is left undefined (NaN), the correction is skipped
    ; and the pipeline writes/plots the uncorrected total flux with a warning.
    cfg['xpoi'] =   61.0d
    cfg['ypoi'] =  263.0d

   ; -------------------------------------------------------------------------
    ; Working frequency range [GHz]
    ; -------------------------------------------------------------------------
    ; The nearest available FITS channels to these values are used.
    cfg['min_freq'] = 3.0d
    cfg['max_freq'] = 18.25d

    ; Frequencies to exclude from all processing [GHz].
    ; The nearest available FITS channel is removed for each listed frequency.
    ; Use [] to keep all frequencies.
    cfg['exclude_freq'] = [4.4d]
    ; -------------------------------------------------------------------------
    ; Calibration
    ; -------------------------------------------------------------------------
    ; Reference frequency used to locate the quiet calibration point.
    ; The nearest available frequency channel is used.
    cfg['cal_freq'] = 9.75d

    ; Half-width, in solar radii, of the central interval searched for the
    ; quiet calibration point. Check the result on the calibration diagnostic.
    cfg['otzentra'] = 0.2d

    ; -------------------------------------------------------------------------
    ; Selection of spatial positions for output spectra
    ; -------------------------------------------------------------------------
    ; Frequency [GHz] whose scan is used to locate the active-region maximum.
    ; If set to 0, the central frequency of the working range is used.
    ; The selected channel and positions must be checked on the base-point plot.
    cfg['max_val_freq'] = 10.0d

    ; Number of spectra to extract around the maximum.
    ; Use an integer (for example 1, 5, 10) or the string 'all' to write spectra
    ; for every scan sample inside [x_from, x_to].
    cfg['num_selected_pos'] = 5L

    ; Spacing between selected spectrum positions, in scan samples.
    ; Default is 1. Values around 5 are often useful when several separated
    ; positions are desired. Ignored when num_selected_pos = 1 or 'all'.
    cfg['sel_pos_step'] = 2L

    ; -------------------------------------------------------------------------
    ; Frequencies shown in multi-frequency plots [GHz]
    ; -------------------------------------------------------------------------
    ; Choose one of the following two modes. Full spatial scans are always
    ; written for every working channel, independently of this plot selection.
    ;
    ; Mode 1: explicit list. The nearest available channels are displayed.
    cfg['plot_freqs'] = [4.031d, 5.156d, 6.094d, 6.75d, 7.781d, $
                         8.906d, 9.75d, 10.594d, 11.25d, 11.906d, 12.75d, $
                         14.25d, 15.75d, 17.20d, 17.5d, 18.2d]
    ;
    ; Mode 2: leave plot_freqs empty and specify first, last, and step.
    ; With step <= 0, up to 9 channels are selected automatically.
    ; cfg['plot_freqs'] = []
    ; cfg['plot_min_freq'] = 3.0d
    ; cfg['plot_max_freq'] = 18.25d
    ; cfg['plot_freq_step'] = 0.0d

    ; -------------------------------------------------------------------------
    ; Quiet-Sun subtraction
    ; -------------------------------------------------------------------------
    ; One or several methods can be processed in one run. ['lin_appr', 'shablon', 'stille_appr']
    cfg['use_methods'] = ['lin_appr', 'stille_appr', 'shablon']

    ; -------------------------------------------------------------------------
    ; Diagnostic and final plots
    ; -------------------------------------------------------------------------
    ; 1: create calibration, quiet-Sun/residual, and base-point diagnostics.
    ; 0: create only the standard final plots.
    cfg['diagnostic_plots'] = 1B

    ; X range [arcsec] used only for diagnostic plots.
    ; It is independent of the physical active-region interval x_from/x_to.
    cfg['plot_xrange'] = [-600.0d, 0.0d]
   
    return, cfg
end
