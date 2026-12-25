function spectr_ratan_get_quite_sun_lin_appr, xr, rat, freq_arr, gra1, gra2

n_freq = n_elements(freq_arr)
quiet_sun = dblarr(n_elements(xr), 1, n_freq)

for ifreq = 0,n_freq-1,1 DO BEGIN
    rfrom = rat(gra1,0,ifreq) + rat(gra1,1,ifreq)
    rto =   rat(gra2,0,ifreq) + rat(gra2,1,ifreq)
    pppt, xr(gra1),xr(gra2),rfrom,rto,a,b
    quiet_sun(*, 0, ifreq) = (xr*a+b)/2
endfor

return, quiet_sun

end
