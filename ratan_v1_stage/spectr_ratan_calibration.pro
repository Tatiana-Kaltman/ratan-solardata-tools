;+
; Calibrate RATAN-600 R/L scan channels (index 0 = R, index 1 = L).
; The calibration point is determined at IFREQ_CAL inside the central interval
;-
pro spectr_ratan_calibration, isRLcal, xr, rat, freq_arr, tqsun, kflux, $ 
    solar_rx, centr_x, otzentra, ifreq_cal, imin

    sz = size(rat)

    ; Subtract the zero level estimated from the two scan edges.
    for j = 0, 1 do begin
        for i = 0, sz[3]-1 do begin
            left  = mean(rat[0:10,j,i])
            right = mean(rat[sz[1]-11:sz[1]-1,j,i])
            mean_rat = (left + right)/2.0d
            rat[*,j,i] = rat[*,j,i] - mean_rat
        endfor
    endfor

    r1x = round(centr_x - solar_rx*otzentra)
    r2x = round(centr_x + solar_rx*otzentra)

    coef = 0.5d
    case isRLcal of
        'Right': vs = rat[r1x:r2x,0,ifreq_cal]
        'Left':  vs = rat[r1x:r2x,1,ifreq_cal]
        else:    vs = rat[r1x:r2x,0,ifreq_cal] + rat[r1x:r2x,1,ifreq_cal]
    endcase

    quiet_point = min(vs, imin)
    imin = imin + centr_x - solar_rx*otzentra

    for i = 0, sz[3]-1 do begin
        if rat[imin,0,i] eq 0 then rat[*,0,i] = 0 else $ 
            rat[*,0,i] = (rat[*,0,i]*tqsun[i]*kflux[i]/rat[imin,0,i]) * coef
        if rat[imin,1,i] eq 0 then rat[*,1,i] = 0 else $ 
            rat[*,1,i] = (rat[*,1,i]*tqsun[i]*kflux[i]/rat[imin,1,i]) * coef
    endfor
end
