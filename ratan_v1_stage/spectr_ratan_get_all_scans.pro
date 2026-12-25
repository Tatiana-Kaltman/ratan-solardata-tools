function spectr_ratan_get_all_scans, xr, rat, freq_arr, quiet_sun, gra1, gra2

n_freq = n_elements(freq_arr)
n1 = n_elements(xr)

ost = dblarr(n1, 2, n_freq)

for ifreq = 0,n_freq-1,1 DO BEGIN
    for mode = 0, 1, 1 DO BEGIN
        ost(*, mode, ifreq) = rat(*,mode,ifreq) - quiet_sun(*, 0, ifreq)
        ost[0:gra1, mode, ifreq]=0.
        ost[gra2:n1-1, mode, ifreq]=0.
    endfor
endfor

return, ost

end
