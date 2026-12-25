;+
; NAME:
;   spectr_ratan_caller
;
; PURPOSE:
;   Permanent v1 driver for one RATAN-600 FITS scan (one azimuth).
;   All observation-specific choices are supplied through CFG.
;
; EXAMPLE:
;   .compile spectr_ratan_default_config
;   .compile config_example
;   cfg = config_example()
;   spectr_ratan_caller, cfg
;-
pro spectr_ratan_caller, cfg

    ; -------------------------------------------------------------------------
    ; Validate the minimum information required for one processing run.
    ; -------------------------------------------------------------------------
    if cfg['input_file'] eq '' then message, 'CFG[input_file] is required.'
    pathfname = file_expand_path(cfg['input_file'])
    if file_test(pathfname) eq 0 then message, 'Input FITS file not found: '+pathfname

    if (finite(cfg['x_from']) eq 0) or (finite(cfg['x_to']) eq 0) then $ 
        message, 'CFG[x_from] and CFG[x_to] are required.'
    if cfg['x_from'] ge cfg['x_to'] then message, 'CFG[x_from] must be smaller than CFG[x_to].'

    ; Resolve the diagnostic plotting interval. It affects plots only.
    plot_xrange = cfg['plot_xrange']
    if (n_elements(plot_xrange) ne 2) or $ 
       (finite(plot_xrange[0]) eq 0) or (finite(plot_xrange[1]) eq 0) then $ 
        plot_xrange = [cfg['x_from'], cfg['x_to']]

    ; Output directory. Keep the FITS path absolute before changing directory.
    outdir = file_expand_path(cfg['outdir'])
    file_mkdir, outdir
    cd, current=old_dir
    cd, outdir

    ; Standard plotting setup used by the package.
    spectr_plot_settings

    ; PARSET is kept as an IDL structure because existing output routines write
    ; its fields into the data-file headers.
    parset = { $ 
        otzentra: double(cfg['otzentra']), $ 
        cal_freq: double(cfg['cal_freq']), $ 
        cal_by: 'Int', $ 
        method: '', $ 
        x_from: double(cfg['x_from']), $ 
        x_to: double(cfg['x_to']), $ 
        pts_by: 'Int', $ 
        units: 'Jy', $ 
        xpoi: double(cfg['xpoi']), $ 
        ypoi: double(cfg['ypoi']) $ 
    }

    ; Process every requested quiet-Sun method independently.
    methods = cfg['use_methods']
    foreach method, methods do begin
        method = strlowcase(strtrim(method,2))

        if (method ne 'lin_appr') and (method ne 'stille_appr') and (method ne 'shablon') then $ 
            message, 'Unknown quiet-Sun method: '+method
        if (method eq 'stille_appr') and (cfg['fitstille'] eq '') then $ 
            message, 'CFG[fitstille] is required for stille_appr.'
        if (method eq 'shablon') and (cfg['qs_template_name'] eq '') then $ 
            message, 'CFG[qs_template_name] is required for shablon.'

        parset.method = method
        postfix = '_'+method

        if cfg['diagnostic_plots'] then begin
            spectr_ratan_main_totflux, pathfname, cfg['fitstille'], cfg['qs_template_name'], $ 
                cfg['ar'], cfg['shift'], cfg['min_freq'], cfg['max_freq'], cfg['exclude_freq'], $ 
                cfg['max_val_freq'], cfg['plot_freqs'], cfg['num_selected_pos'], $ 
                cfg['sel_pos_step'], parset, prefix, postfix, name_file_out_spectra, $ 
                name_file_out_scans, wincnt, trace=plot_xrange, $ 
                plot_min_freq=cfg['plot_min_freq'], $ 
                plot_max_freq=cfg['plot_max_freq'], $ 
                plot_freq_step=cfg['plot_freq_step']
        endif else begin
            spectr_ratan_main_totflux, pathfname, cfg['fitstille'], cfg['qs_template_name'], $ 
                cfg['ar'], cfg['shift'], cfg['min_freq'], cfg['max_freq'], cfg['exclude_freq'], $ 
                cfg['max_val_freq'], cfg['plot_freqs'], cfg['num_selected_pos'], $ 
                cfg['sel_pos_step'], parset, prefix, postfix, name_file_out_spectra, $ 
                name_file_out_scans, wincnt, $ 
                plot_min_freq=cfg['plot_min_freq'], $ 
                plot_max_freq=cfg['plot_max_freq'], $ 
                plot_freq_step=cfg['plot_freq_step']
        endelse

        ; Read the newly written spectra/scans and create the standard combined plot.
        spectr_ratan_read_spectra, 6, name_file_out_spectra, $ 
            mainstr_sp, parstr_sp, freqs, pos, right, left, quiet_sp

        spectr_ratan_read_scans, 7, name_file_out_scans, $ 
            mainstr_sc, parstr_sc, points, freqs_sc, right_sc, left_sc, quiet_sc, pos_angle
        
        spectr_ratan_plot_spectra_scans, prefix, postfix, wincnt, pos, right, left, freqs, $ 
            points, freqs_sc, right_sc, left_sc, cfg['x_from'], cfg['x_to'], $ 
            panel_freqs=cfg['plot_freqs'], plot_min_freq=cfg['plot_min_freq'], $ 
            plot_max_freq=cfg['plot_max_freq'], plot_freq_step=cfg['plot_freq_step']
            
      endforeach

    cd, old_dir
end
