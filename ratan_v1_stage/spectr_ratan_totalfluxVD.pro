pro spectr_ratan_totalfluxVD, ost,dx,freq_arr, gra1, az,gra2,xpoi, ypoi,sol_dec, solar_p,solar_r $; in
                              ,totalflux, totalfluxVD, corr_vert_DNA ; out          
n_freq = n_elements(freq_arr)
totalflux = dblarr(2, n_freq)
totalfluxVD = dblarr(2, n_freq)
corr_vert_DNA  = dblarr(n_freq)

x_vert=asu_ratan_distance(xpoi, ypoi, asu_ratan_position_angle(az, sol_dec, solar_p), solar_r = solar_r, scan_pos = scan_pos)
for ifreq = 0,n_freq-1,1 DO BEGIN
teta_dna=60.*7.5*30./freq_arr(ifreq )
corr_vert_DNA(ifreq )=exp(-4.*alog(2)*x_vert^2/teta_dna^2)
    for mode = 0, 1, 1 DO BEGIN
        totalflux(mode, ifreq) = 1.d-4*dx*total(ost(gra1:gra2,mode,ifreq),1); sfu
       totalfluxVD(mode, ifreq)=totalflux(mode, ifreq)/corr_vert_DNA(ifreq ) ; to do if zero
     endfor
endfor
end
