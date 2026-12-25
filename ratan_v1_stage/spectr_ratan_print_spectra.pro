;+
; Write spectra at selected spatial positions.
;-
pro spectr_ratan_print_spectra, fnum, prefix, postfix, hdr, xr, ost, quiet_sun, $ 
    freq_arr, parset, shift, ipox, name_file_out_spectra

    name_file_out_spectra = 'RATAN_AR'+prefix+'_SPECTRA_'+postfix+'.dat'
    openw, fnum, name_file_out_spectra

    printf, fnum, '# RATAN Spectra-At-Positions Data File v 1.1'
    spectr_ratan_header_output, fnum, hdr
    spectr_ratan_print_header_struct, fnum, parset

    num_selected_pos = n_elements(ipox)
    n_freq = n_elements(freq_arr)

    printf, fnum, '# N_POS = ' + string(num_selected_pos)
    printf, fnum, '# N_FREQS = ' + string(n_freq)
    printf, fnum, '# repeated data-column order for every position: R, L, quiet Sun'

    x3 = indgen(num_selected_pos)*3
    lng = num_selected_pos*3

    out_x = dblarr(lng)
    out_x[x3]     = xr[ipox]
    out_x[x3 + 1] = xr[ipox]
    out_x[x3 + 2] = xr[ipox]

    sz = size(ost)
    out = dblarr(lng, sz[3])
    out[x3,*]     = reform(ost[ipox,0,*])
    out[x3 + 1,*] = reform(ost[ipox,1,*])
    out[x3 + 2,*] = reform(quiet_sun[ipox,0,*])

    format = '('+string(n_elements(out_x)+1)+'e16.7)'
    printf, fnum, shift, out_x, format=format

    for ifreq = 0, n_freq-1 do $ 
        printf, fnum, freq_arr[ifreq], out[*,ifreq], format=format

    close, fnum
end
