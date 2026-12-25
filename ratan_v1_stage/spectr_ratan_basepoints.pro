;+
; Select spatial positions for spectrum extraction around the maximum of a
; reference-frequency scan. The nearest available channel to MAX_VAL_FREQ is used.
;-
pro spectr_ratan_basepoints, isRLpos, xr, rat, freq_arr, max_val_freq, gra1, gra2, $ 
    sel_pos_step, ipox, vs, frp, ifreq_base, a, b, xg, yg, ig

    ff = min(abs(freq_arr - max_val_freq), ifreq_base)

    case isRLpos of
        'Right': vs = rat[*,0,ifreq_base]
        'Left':  vs = rat[*,1,ifreq_base]
        else:    vs = rat[*,0,ifreq_base] + rat[*,1,ifreq_base]
    endcase

    frp = freq_arr[ifreq_base]

    pppt, xr[gra1], xr[gra2], vs[gra1], vs[gra2], a, b
    ost = vs - (xr*a + b)

    xg = xr[gra1:gra2]
    yg = ost[gra1:gra2]
    yg_max = max(yg, ig)

    center = (n_elements(ipox)-1)/2
    for i = 0, n_elements(ipox)-1 do begin
        ipos = ig + (i-center)*sel_pos_step
        if (ipos lt 0) or (ipos ge n_elements(xg)) then $ 
            message, 'Selected spectrum positions extend outside x_from/x_to. Reduce num_selected_pos or sel_pos_step.'
        ipox[i] = ipos
    endfor

    ipox = ipox + gra1
end
