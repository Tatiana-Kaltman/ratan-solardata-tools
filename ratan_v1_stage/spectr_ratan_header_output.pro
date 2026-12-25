pro spectr_ratan_header_output, fnum, hdr

printf,fnum, '# generated at ', SYSTIME()
printf,fnum, spectr_ratan_header_par_descr(hdr, 'DATE-OBS') ; row = 10;
printf,fnum, spectr_ratan_header_par_descr(hdr, 'TIME-OBS') ; row = 11;
printf,fnum, spectr_ratan_header_par_descr(hdr, 'CDELT1')   ; row = 20;
printf,fnum, spectr_ratan_header_par_descr(hdr, 'AZIMUTH')  ; row = 25;
printf,fnum, spectr_ratan_header_par_descr(hdr, 'SOL_DEC')  ; row = 27
printf,fnum, spectr_ratan_header_par_descr(hdr, 'SOLAR_R')  ; row = 29
printf,fnum, spectr_ratan_header_par_descr(hdr, 'SOLAR_P')  ; row = 30
printf,fnum, spectr_ratan_header_par_descr(hdr, 'SOLAR_B')  ; row = 31

solar_p = fxpar(hdr,"SOLAR_P")
azimuth = fxpar(hdr,'AZIMUTH')
sol_dec = fxpar(hdr,'SOL_DEC')

ratan_p = asu_ratan_position_angle(azimuth, sol_dec, solar_p)
printf,fnum, '# RATAN_P = ' + string(ratan_p)

end
