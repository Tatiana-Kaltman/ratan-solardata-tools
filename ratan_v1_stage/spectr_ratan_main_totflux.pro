;+
; NAME:
;   spectr_ratan_main_totflux
;
; PURPOSE:
;   Process one RATAN-600 FITS scan: calibration, quiet-Sun subtraction,
;   active-region spectra/scans, total flux, optional vertical-pattern
;   correction, and standard/diagnostic plots.
;-
pro spectr_ratan_main_totflux, pathfname, fitstille, qs_template_name, ar, shift, $ 
    min_freq, max_freq, exclude_freq, max_val_freq, requested_plot_freqs, $ 
    num_selected_pos, sel_pos_step, parset, $ 
    prefix, postfix, name_file_out_spectra, name_file_out_scans, wincnt, trace=trace, $ 
    plot_min_freq=plot_min_freq, plot_max_freq=plot_max_freq, $ 
    plot_freq_step=plot_freq_step

    ; Read RATAN FITS data in the requested frequency range.
    spectr_ratan_fits_read, pathfname, min_freq, max_freq, exclude_freq, $ 
        hdr, rat, cdelt1, solar_r, centr_x, file_pref_ratan, ext3, work_freqs

    if strtrim(ar,2) eq '' then prefix = file_pref_ratan else prefix = ar+'_'+file_pref_ratan

    ; Frequencies used only by diagnostic figures. All calculations and output
    ; data continue to use the complete WORK_FREQS array.
    plot_freqs = spectr_ratan_select_plot_freqs(work_freqs, requested_plot_freqs, $ 
        plot_min_freq, plot_max_freq, plot_freq_step)

    sz = size(rat)
    xr = (findgen(sz[1]) + shift - centr_x)*cdelt1
    if keyword_set(trace) then xra = trace + shift*cdelt1

    ; Resolve the reference frequency used for spatial spectrum positions.
    if (finite(max_val_freq) eq 0) or (max_val_freq le 0) then begin
        ifreq_mid = (n_elements(work_freqs)-1)/2
        max_val_freq_use = work_freqs[ifreq_mid]
    endif else begin
        ff = min(abs(work_freqs-max_val_freq), ifreq_mid)
        max_val_freq_use = work_freqs[ifreq_mid]
    endelse
    print, 'Spectrum-position reference frequency: ', max_val_freq_use, ' GHz'

    ; Find the nearest calibration-frequency channel.
    ff = min(abs(work_freqs-parset.cal_freq), ifreq_cal)

    wincnt = 0
    fnum = 3

    ; Calibrate both polarization channels.
    spectr_ratan_calibration, parset.cal_by, xr, rat, work_freqs, ext3.tqsun, ext3.kflux, $ 
        solar_r/cdelt1, centr_x, parset.otzentra, ifreq_cal, imin

    if keyword_set(trace) then $ 
        spectr_RATAN_plot_calibration_select_freq, prefix, xr, rat, work_freqs, $ 
            plot_freqs, ifreq_cal, imin, wincnt

    ; Estimate the quiet Sun and find the active-region boundaries.
    quiet_sun = spectr_ratan_get_quite_sun(prefix, xr, rat, work_freqs, parset, $ 
        ext3.tqsun, ext3.kflux, wincnt, plot_freqs, fitstille, qs_template_name, $ 
        fnum, gra1, gra2, exclude_freq, trace=keyword_set(trace))

    ; Active-region residual after quiet-Sun subtraction.
    ost = spectr_ratan_get_all_scans(xr, rat, work_freqs, quiet_sun, gra1, gra2)

    ; Total active-region flux.
    dx = fxpar(hdr, 'CDELT1')
    sol_dec = fxpar(hdr, 'SOL_DEC')
    solar_p = fxpar(hdr, 'SOLAR_P')
    az = fxpar(hdr, 'AZIMUTH')

    vd_available = (finite(parset.xpoi) ne 0)  and  (finite(parset.ypoi) ne 0)
    if vd_available then begin
        spectr_ratan_totalfluxVD, ost, dx, work_freqs, gra1, az, gra2, $ 
            parset.xpoi, parset.ypoi, sol_dec, solar_p, solar_r, $ 
            totalflux, totalfluxVD, corr_vert_DNA
    endif else begin
        print, 'WARNING: xpoi/ypoi are not defined. Vertical antenna-pattern correction is skipped.'
        totalflux = spectr_ratan_totalflux(prefix, ost, dx, work_freqs, gra1, gra2)
        n_freq = n_elements(work_freqs)
        totalfluxVD = dblarr(2,n_freq) + !values.d_nan
        corr_vert_DNA = dblarr(n_freq) + !values.d_nan
    endelse

    fnum++
    spectr_ratan_print_totalflux, prefix, postfix, work_freqs, totalflux, totalfluxVD, $ 
        corr_vert_DNA, vd_available=vd_available
    spectr_ratan_plot_totalflux, prefix, postfix, work_freqs, totalflux, totalfluxVD, $ 
        wincnt, vd_available=vd_available, plot_min_freq=plot_min_freq, $ 
        plot_max_freq=plot_max_freq

    ; Diagnostic: calibrated data, quiet Sun, and residual active-region signal.
    if keyword_set(trace) then $ 
        spectr_ratan_plot_get_all_scans, prefix, xr, rat, ost, quiet_sun, $ 
            work_freqs, plot_freqs, xra, gra1, gra2, wincnt, postfix=postfix

    ; Select positions for output spectra.
    all_positions = 0B
    if size(num_selected_pos,/type) eq 7 then $ 
        all_positions = strlowcase(strtrim(num_selected_pos,2)) eq 'all'

    if all_positions then begin
        ipox = lindgen(gra2-gra1+1) + gra1
        print, 'Spectrum positions: all ', n_elements(ipox), ' samples inside x_from/x_to.'
    endif else begin
        npos = long(num_selected_pos)
        if npos lt 1 then message, 'num_selected_pos must be a positive integer or the string ALL.'
        ipox = intarr(npos)
        spectr_ratan_basepoints, parset.pts_by, xr, rat, work_freqs, max_val_freq_use, $ 
            gra1, gra2, sel_pos_step, ipox, vs, freq_base, ifreq_base, a, b, xg, yg, ig

        if keyword_set(trace) then $ 
            spectr_RATAN_plot_basepoints, prefix, parset.pts_by, xr, rat, vs, ipox, $ 
                freq_base, ifreq_base, a, b, xg, yg, ig, xra, gra1, gra2, wincnt
    endelse

    ; Write spectra and full spatial scans for every working frequency channel.
    fnum_sp = fnum + 1
    spectr_ratan_print_spectra, fnum_sp, prefix, postfix, hdr, xr, ost, quiet_sun, $ 
        work_freqs, parset, shift, ipox, name_file_out_spectra

    fnum_sc = fnum + 2
    spectr_ratan_print_scans, fnum_sc, prefix, postfix, hdr, xr, ost, quiet_sun, $ 
        work_freqs, parset, shift, gra1, gra2, name_file_out_scans
end
