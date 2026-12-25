pro spectr_ratan_print_scans, fnum, prefix, postfix, hdr, xr, ost, quiet_sun, $ 
    freq_arr, parset, shift, gra1, gra2, name_file_out_scans

name_file_out_scans = 'RATAN_AR'+prefix+'_SCANS_'+postfix+'.dat'
openw, fnum, name_file_out_scans

printf,fnum,'#  RATAN All Working-Frequency Scans Data File v 1.0.20.520 '
spectr_ratan_header_output, fnum, hdr
spectr_ratan_print_header_struct, fnum, parset

n_freq = n_elements(freq_arr)
num_scan_points = gra2 - gra1 + 1
 
printf,fnum, '# N_FREQS = ' + string(n_freq)
printf,fnum, '# N_POINTS = ' + string(num_scan_points)
 
all_freq_idx = lindgen(n_freq)

format = '(a, ('+string(n_freq)+'e16.7))'
printf,fnum,'# all working frequencies [GHz]', freq_arr, FORMAT = format
printf,fnum,'# repeated data-column order for every frequency: R, L, quiet Sun'

fr3 = indgen(n_freq)*3
lng = n_freq*3

out_fr=dblarr(lng)
out_fr[fr3    ] =freq_arr(all_freq_idx)
out_fr[fr3 + 1] =freq_arr(all_freq_idx)
out_fr[fr3 + 2] =freq_arr(all_freq_idx)

sz = size(ost)
out_scan=dblarr(sz(1),lng)

;right_scan = REFORM(ost(*,0,n_sl))
;left_scan = REFORM(ost(*,1,n_sl))

out_scan[*, fr3    ] = REFORM(ost(*,0,all_freq_idx))
out_scan[*, fr3 + 1] = REFORM(ost(*,1,all_freq_idx))
out_scan[*, fr3 + 2] = REFORM(quiet_sun(*,0,all_freq_idx))

format = '('+string(n_elements(out_fr)+1)+'e16.7)'
printf, fnum, shift,out_fr, FORMAT = format

for ix = gra1,gra2,1 DO printf, fnum, xr(ix), out_scan(ix,*),    FORMAT = format 
close, fnum

end
