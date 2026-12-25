pro ratan_plot_qs_level_by_stille, prefix, xlim1, xlim2, gra1, gra2, $ 
    fr_slct, work_freqs, xr, xr2, rat, rat_qs, quiet_sun, wincnt

    black=0 & red=200 & blue=100 & green=40
    spectr_plot_settings
    loadct, 12
    device, get_scr=scr, decomposed=0

    xra = [-1200.0,1200.0]

    num_selected_freq = n_elements(fr_slct)
    n_sl = lonarr(num_selected_freq)
    for i = 0L, num_selected_freq-1L do begin
        dummy = min(abs(work_freqs-fr_slct[i]), ifr)
        n_sl[i] = ifr
    endfor

    ; Linear approximation is displayed for comparison only.
    num = n_elements(work_freqs)
    quiet_sun_lin = dblarr(n_elements(xr),2,num)
    for j = 0, 1 do begin
        for ifreq = 0L, num-1L do begin
            rfrom = rat[gra1,j,ifreq]
            rto = rat[gra2,j,ifreq]
            pppt, xr[gra1], xr[gra2], rfrom, rto, a, b
            quiet_sun_lin[*,j,ifreq] = xr*a+b
        endfor
    endfor

    n_pages = long((num_selected_freq+8L)/9L)
    item_dat = ['scan','reference QS scan','Stille QS / residual', $ 
                'linear QS / residual']
    color_dat = [black,blue,red,green]

    for j = 0, 1 do begin
        IV = j eq 0 ? 'R' : 'L'

        for ipage = 0L, n_pages-1L do begin
            first_panel = 9L*ipage
            last_panel = (first_panel+8L) < (num_selected_freq-1L)

            !p.multi = [0,3,3]
            window, wincnt, xs=scr[0]*0.95, ys=scr[1]*0.95
            wincnt++

            for ip = first_panel, last_panel do begin
                ifreq = n_sl[ip]
                f_str = strtrim(string(work_freqs[ifreq], format='(F7.3)'),2)
                title = IV+'  '+f_str+' GHz'
                ymax = max(rat[*,j,ifreq])
                ymin = max(quiet_sun[*,j,ifreq])/2.0

                plot, xr, rat[*,j,ifreq], xra=xra, yra=[ymin,ymax], $ 
                      xsty=1, ysty=1, linestyle=0, color=black, thick=1.0, $ 
                      title=title, xtitle='Scan coordinate, arcsec', $ 
                      ytitle='Flux density, Jy/arcsec'
                oplot, xr2, rat_qs[*,j,ifreq], linestyle=2, color=blue, $ 
                       thick=1.0

                qs = quiet_sun[*,j,ifreq]
                qs_lin = quiet_sun_lin[*,j,ifreq]
                region_scan = rat[*,j,ifreq]-qs
                region_scan_lin = rat[*,j,ifreq]-qs_lin

                oplot, xr[gra1:gra2], qs[gra1:gra2], color=red, thick=2.5
                oplot, xr[gra1:gra2], region_scan[gra1:gra2]+ymin, $ 
                       color=red, thick=2.5
                oplot, xr[gra1:gra2], qs_lin[gra1:gra2], color=green, $ 
                       thick=2.5
                oplot, xr[gra1:gra2], region_scan_lin[gra1:gra2]+ymin, $ 
                       color=green, thick=2.5

                if ip eq first_panel then $ 
                    spu_legend, item_dat, box=0, number=1, $ 
                        linestyle=[0,2,0,0], thick=[1.0,1.0,2.5,2.5], $ 
                        charsize=1.25, spacing=1.25, pspacing=1, $ 
                        colors=color_dat, /right
            endfor

            if n_pages eq 1 then begin
                png_name = prefix+'_qs_level_and_scans_'+IV+'.png'
            endif else begin
                page_tag = strtrim(string(ipage+1L, format='(I2.2)'),2)
                png_name = prefix+'_qs_level_and_scans_'+IV+'_'+page_tag+'.png'
            endelse
            write_png, png_name, tvrd(/true)
            print, 'Saved Stille quiet-Sun comparison: '+png_name
        endfor
    endfor

    !p.multi = [0,1,1]
end
