pro spectr_ratan_plot_get_all_scans, prefix, xr, rat, ost, quiet_sun, $ 
    freq_arr, plot_freqs, xra, gra1, gra2, wincnt, postfix=postfix

    ; Include the subtraction method in the filename to avoid overwriting.
    if n_elements(postfix) eq 0 then postfix = ''

    black=0 & red=200 & blue=100 & green=40
    loadct, 12
    device, get_scr=scr, decomposed=0

    num_selected_freq = n_elements(plot_freqs)
    n_sl = lonarr(num_selected_freq)
    for i = 0L, num_selected_freq-1L do begin
        dummy = min(abs(freq_arr-plot_freqs[i]), ifr)
        n_sl[i] = ifr
    endfor

    n_pages = long((num_selected_freq+8L)/9L)
    item_dat = ['scan','AR boundaries','quiet Sun','AR residual']
    color_dat = [black,red,red,blue]

    for mode = 0, 1 do begin
        smode = mode eq 0 ? 'R' : 'L'

        for ipage = 0L, n_pages-1L do begin
            first_panel = 9L*ipage
            last_panel = (first_panel+8L) < (num_selected_freq-1L)

            !p.multi = [0,3,3]
            window, wincnt, xs=1800, ys=1000
            wincnt++

            for ip = first_panel, last_panel do begin
                ifreq = n_sl[ip]
                freq3 = freq_arr[ifreq]
                raz = rat[*,mode,ifreq]
                title = strtrim(string(freq3, format='(F7.3)'),2)+' GHz'

                plot, xr, raz, xra=xra, xsty=1, linestyle=0, color=black, charsize=3., $ 
                      thick=2.5, title=title, xtitle='Scan coordinate, arcsec', $ 
                      ytitle='Flux density, Jy/arcsec'

                xlin = [xr[gra1],xr[gra2]]
                ylin = [raz[gra1],raz[gra2]]
                oplot, xlin, ylin, psym=7, color=red, thick=3.5
                ; Quiet Sun is a common profile for R and L (second index 0).
                oplot, xr, quiet_sun[*,0,ifreq], color=red, thick=2.5
                oplot, xr[gra1:gra2], ost[gra1:gra2,mode,ifreq], $ 
                       color=blue, thick=2.5

                if ip eq first_panel then $ 
                    spu_legend, item_dat, box=0, number=1, $ 
                        linestyle=[0,0,0,0], psym=[0,7,0,0], thick=[2.5,2.5,2.5,2.5], $ 
                        charsize=1.3, spacing=1.3, pspacing=1, $ 
                        colors=color_dat, /left, /bottom
            endfor

            if n_pages eq 1 then begin
                png_name = 'AR_'+prefix+'_all_'+smode+postfix+'.png'
            endif else begin
                page_tag = strtrim(string(ipage+1L, format='(I2.2)'),2)
                png_name = 'AR_'+prefix+'_all_'+smode+postfix+'_'+page_tag+'.png'
            endelse
            write_png, png_name, tvrd(/true)
            print, 'Saved scan plot: '+png_name
        endfor
    endfor

    !p.multi = [0,1,1]
end
