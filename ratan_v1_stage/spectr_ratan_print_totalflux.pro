;+
; Write active-region total flux. If VD_AVAILABLE is false, VD-related columns
; are written as NaN and only the uncorrected flux is scientifically defined.
;-
pro spectr_ratan_print_totalflux, prefix, postfix, freq_arr, totalflux, totalfluxVD, $ 
    corr_vert_DNA, vd_available=vd_available

    name_file_totalflux = 'RATAN_AR'+prefix+'_totalflux_'+postfix+'.dat'
    get_lun, lun
    openw, lun, name_file_totalflux

    printf, lun, '# freq_GHz  R_sfu  L_sfu  VD_factor  R_VD_sfu  L_VD_sfu'
    if ~keyword_set(vd_available) then $ 
        printf, lun, '# VD correction was not applied because xpoi/ypoi were not provided.'

    n_freq = n_elements(freq_arr)
    for ifreq = 0, n_freq-1 do begin
        printf, lun, freq_arr[ifreq], totalflux[0,ifreq], totalflux[1,ifreq], $ 
            corr_vert_DNA[ifreq], totalfluxVD[0,ifreq], totalfluxVD[1,ifreq], $ 
            format='(6e16.7)'
    endfor

    free_lun, lun
end
