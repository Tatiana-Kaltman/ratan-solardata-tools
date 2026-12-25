;+
; Standard total-flux figure. With VD_AVAILABLE set, both corrected and
; uncorrected fluxes are shown. Otherwise only the uncorrected flux is plotted.
;-
pro spectr_ratan_plot_totalflux, prefix, postfix, work_freqs, totalflux, totalfluxVD, $ 
    wincnt, vd_available=vd_available, plot_min_freq=plot_min_freq, $ 
    plot_max_freq=plot_max_freq

    black=0 & red=200 & green=40
    thickline=2.
    loadct, 12
    plot_lo = 3.0d
    plot_hi = 18.0d
    if n_elements(plot_min_freq) gt 0 then plot_lo = double(plot_min_freq)
    if n_elements(plot_max_freq) gt 0 then plot_hi = double(plot_max_freq)
    if finite(plot_lo) eq 0 then plot_lo = 3.0d
    if finite(plot_hi) eq 0 then plot_hi = 18.0d
    if plot_lo gt plot_hi then begin
        plot_swap = plot_lo
        plot_lo = plot_hi
        plot_hi = plot_swap
    endif

    plot_idx = where((work_freqs ge plot_lo) and (work_freqs le plot_hi), $ 
                     n_plot_freqs)
    if n_plot_freqs eq 0 then begin
        print, 'WARNING: no total-flux frequencies in plotting range ', $ 
               plot_lo, ' ... ', plot_hi, $ 
               ' GHz. The full available range will be plotted.'
        plot_idx = lindgen(n_elements(work_freqs))
        plot_lo = min(work_freqs)
        plot_hi = max(work_freqs)
    endif
    plot_work_freqs = work_freqs[plot_idx]
    plot_xrange = [plot_lo,plot_hi]
    if plot_xrange[0] eq plot_xrange[1] then $ 
        plot_xrange = plot_xrange + [-0.05d,0.05d]
    ;!X.MARGIN=[6,3]
    ;!Y.MARGIN=[3,3]   
    !p.multi = [0,2,2]
    window, wincnt, xs=1000, ys=1000
    wincnt++

    for mode = 0, 1 do begin
        smode = mode eq 0 ? 'R' : 'L'
        if keyword_set(vd_available) then begin
            plot, plot_work_freqs, totalfluxVD[mode,plot_idx], $ 
                xra=plot_xrange, xsty=1, $ 
                linestyle=0,  thick=thickline, xtitle='Frequency, GHz', $ 
                ytitle='Flux, sfu', title='total flux '+smode + ', linear'
             
            oplot, plot_work_freqs, totalfluxVD[mode,plot_idx], $ 
                   color=red, thick=thickline, psym=6
             oplot, plot_work_freqs, totalflux[mode,plot_idx], $ 
                   color=black, psym=-5
            spu_legend, ['VD corrected','uncorrected'], box=0, number=1, psym = [6,5], $ 
                linestyle=[0,0], thick=[thickline,thickline], charsize=1.3, $ 
                spacing=1.3, pspacing=1, colors=[red,black], /left, /bottom
        endif else begin
            plot, plot_work_freqs, totalflux[mode,plot_idx], $ 
                xra=plot_xrange, xsty=1,  psym=-6, $ 
                linestyle=0,  thick=thickline, xtitle='Frequency, GHz', $ 
                ytitle='Flux, sfu', title='total flux '+smode+' (no VD correction)'+ ', linear'
       endelse
    endfor

    for mode = 0, 1 do begin
        smode = mode eq 0 ? 'R' : 'L'
        flux_plot = keyword_set(vd_available) ? $ 
            abs(totalfluxVD[mode,plot_idx]) : abs(totalflux[mode,plot_idx])
        plot_color = keyword_set(vd_available) ? red : black
        ymax = max(flux_plot)*1.1
        ymin = max([1d-12, 0.01d*ymax])
        plot, plot_work_freqs, flux_plot, xra=plot_xrange, xsty=1, ysty=1, $ 
            yra=[ymin,ymax], /xlog, /ylog, linestyle=0, color=black, $ 
            thick=thickline, $ 
            xtitle='Frequency, GHz', $ 
            ytitle='Flux, sfu', title='total flux '+smode +', log-log'
        if keyword_set(vd_available) then begin
            oplot, plot_work_freqs, totalfluxVD[mode,plot_idx], color=red, psym=6
             oplot, plot_work_freqs, totalflux[mode,plot_idx], color=black, psym=5
            spu_legend, ['VD corrected','uncorrected'], box=0, number=1, psym = [6,5], $ 
                linestyle=[0,0], thick=[thickline,thickline], charsize=1.3, $ 
                spacing=1.3, pspacing=1, colors=[red,black], /left, /bottom 
        endif else begin
            oplot, plot_work_freqs, totalflux[mode,plot_idx], color=black, psym=6
        endelse
    endfor

    write_png, 'AR_'+prefix+'_total_flux'+postfix+'.png', tvrd(/true)
end
