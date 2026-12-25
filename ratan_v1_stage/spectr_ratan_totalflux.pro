function spectr_ratan_totalflux, prefix, ost,dx,freq_arr, gra1, gra2

n_freq = n_elements(freq_arr)
totalflux = dblarr(2, n_freq)

for ifreq = 0,n_freq-1,1 DO BEGIN
    for mode = 0, 1, 1 DO BEGIN
        totalflux(mode, ifreq) = 1.d-4*dx*total(ost(gra1:gra2,mode,ifreq),1); sfu
     endfor
endfor

return, totalflux

end
