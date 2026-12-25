pro spectr_RATAN_plot_calibration_select_freq, prefix, xr, rat, work_freqs, $ 
    plot_freqs, num, icalib, wincnt

    spectr_plot_settings
    black=0 & blue=100 & red=200 & green=40
    ;loadct, 12
    device, get_scr=scr, decomposed=0

    num_selected_freq = n_elements(plot_freqs)
    n_sl = lonarr(num_selected_freq)
    for i = 0L, num_selected_freq-1L do begin
        dummy = min(abs(work_freqs-plot_freqs[i]), ifr)
        n_sl[i] = ifr
    endfor

    n_pages = long((num_selected_freq+8L)/9L)
    for ipage = 0L, n_pages-1L do begin
        first_panel = 9L*ipage
        last_panel = (first_panel+8L) < (num_selected_freq-1L)

        !p.multi = [0,3,3]
        window, wincnt, xs=1800, ys=1000
        wincnt++

        for k = first_panel, last_panel do begin
            ifr = n_sl[k]
            f_str = strtrim(string(work_freqs[ifr], format='(F7.3)'),2)
            ymax=max([rat[*,0,ifr],rat[*,1,ifr]])
            plot, xr, rat[*,0,ifr], xra=[-1300,1300],yra=[0,1.1*ymax], xsty=1, ysty=1, THICK=2., xtitle='Scan coordinate, arcsec', ytitle='Flux density, Jy/arcsec',charsize=3., $ 
                    title=f_str+' GHz'
            oplot, xr, rat[*,0,ifr], color=green, thick=2.5      
            oplot, xr, rat[*,1,ifr], color=blue, thick=2.

            xlin = [xr[icalib], xr[icalib]]
            ylin = [0, rat[icalib,0,ifr]]
            oplot, xlin, ylin, color=red, thick=3.0

            if k eq first_panel then $ 
                spu_legend, ['R scan','L scan','TQsun point'], box=0, $ 
                    number=1, linestyle=[0,0,0], thick=[2.0,2.0,3.0], $ 
                    charsize=1.3, spacing=1.3, pspacing=1, $ 
                    colors=[green, blue, red], /left
        endfor

        cal_str = strtrim(string(work_freqs[num], format='(F7.3)'),2)
        if n_pages eq 1 then begin
            png_name = 'AR_'+prefix+'_calibr_freq.png'
        endif else begin
            page_tag = strtrim(string(ipage+1L, format='(I2.2)'),2)
            png_name = 'AR_'+prefix+'_calibr_freq_'+page_tag+'.png'
        endelse
        write_png, png_name, tvrd(/true)
        print, 'Saved calibration plot: '+png_name+' (calibration '+cal_str+' GHz)'
    endfor

    !p.multi = [0,1,1]
end
