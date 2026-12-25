function spectr_ratan_get_quite_sun, prefix, xr, rat, work_freqs, parset, $
    tqsun, kflux, wincnt, plot_freqs, fitstille, qs_template_name, fnum, $
    gra1, gra2, exclude_freq, trace=trace

; Select the active-region boundaries on the scan.
ff = min(abs(xr - parset.x_from), gra1)
ff = min(abs(xr - parset.x_to),   gra2)

; Select the quiet-Sun method.  All supported methods return a quiet-Sun
; profile that can be subtracted from both calibrated polarization channels.
case parset.method of

    'lin_appr': begin
        ; Linear interpolation between the two active-region boundaries.
        quiet_sun = spectr_ratan_get_quite_sun_lin_appr( $
            xr, rat, work_freqs, gra1, gra2)
    end

    'stille_appr': begin
        ; Quiet-Sun profile derived from a separate quiet-Sun RATAN FITS scan.
        ; R and L channels are averaged before the polynomial fit.
        ff = min(abs(work_freqs - parset.cal_freq), ifreq_cal)
        quiet_sun = spectr_ratan_get_quite_sun_stille_appr( $
            prefix, xr, rat, work_freqs, gra1, gra2, parset.cal_by, $
            parset.otzentra, ifreq_cal, tqsun, kflux, wincnt, plot_freqs, $
            fitstille, exclude_freq, trace=keyword_set(trace))
    end

    'shablon': begin
        ; Quiet-Sun profile from a precomputed template created by qs_shablon.pro.
        quiet_sun = spectr_ratan_get_quite_sun_shablon( $
            xr, rat, work_freqs, gra1, gra2, qs_template_name, wincnt, $
            prefix, fnum, plot_freqs, trace=keyword_set(trace))
    end

    else: message, 'Unknown quiet-Sun method: ' + parset.method

endcase

return, quiet_sun
end
