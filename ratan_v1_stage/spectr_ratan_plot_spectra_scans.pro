pro spectr_ratan_plot_spectra_scans, prefix, postfix, wincnt, pos, right, $ 
    left, freqs, points, freqs_sc, right_sc, left_sc, xlim1, xlim2, $ 
    panel_freqs=panel_freqs, plot_min_freq=plot_min_freq, $ 
    plot_max_freq=plot_max_freq, plot_freq_step=plot_freq_step

    name_file_out_spectra_scan_png = $ 
        'RATAN_AR'+prefix+'_SPECTRA_SCANS'+postfix+'.png'

    old_charsize = !P.CHARSIZE
    old_multi = !P.MULTI
    old_position = !P.POSITION
    !P.CHARSIZE = 1.5

    loadct, 39
    black=0 
    line_thick=1.5
    line_thick_leg=line_thick
    charsize_leg=1.5
    line_thick_legsc=line_thick
    charsize_legsc=1.5

    ; The frequency limits affect this figure only.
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

    ifreq_plot = where((freqs ge plot_lo) and (freqs le plot_hi), nfreq_plot)
    if nfreq_plot eq 0 then begin
        print, 'WARNING: no spectral frequencies in plotting range ', $ 
               plot_lo, ' ... ', plot_hi, $ 
               ' GHz. The full available range will be plotted.'
        ifreq_plot = lindgen(n_elements(freqs))
        plot_lo = min(freqs)
        plot_hi = max(freqs)
    endif
    freqs_plot = freqs[ifreq_plot]
    plot_xrange = [plot_lo,plot_hi]
    if plot_xrange[0] eq plot_xrange[1] then $ 
        plot_xrange = plot_xrange+[-0.05d,0.05d]

    ; Position legend shared by the linear and logarithmic spectrum panels.
    n_pos = n_elements(pos)
    pos_colors = fltarr(n_pos)
    pos_items = strarr(n_pos)
    pos_colors[0] = black
    for i = 0L, n_pos-1L do begin
        pos_items[i] = strtrim(string(pos[i],format='(F7.1)'),2)+' arcsec'
        if i gt 0 then $ 
            pos_colors[i] = 230L-(i-1L)*long(200L/((n_pos-1L) > 1L))
    endfor

    ; Select the frequencies displayed in the scan panels. The scan data file
    ; itself contains every working frequency channel.
    scan_plot_freqs = spectr_ratan_select_plot_freqs(freqs_sc, panel_freqs, $ 
        plot_min_freq, plot_max_freq, plot_freq_step, quiet=1B)
    n_scans = n_elements(scan_plot_freqs)
    scan_idx = lonarr(n_scans)
    for i = 0L, n_scans-1L do begin
        dummy = min(abs(freqs_sc-scan_plot_freqs[i]), i_near)
        scan_idx[i] = long(i_near)
    endfor

    ; Frequency legend used by the scan panels.
    scan_colors = fltarr(n_scans)
    scan_items = strarr(n_scans)
    scan_colors[0] = black
    for i = 0L, n_scans-1L do begin
        scan_items[i] = strtrim(string(scan_plot_freqs[i],format='(F6.2)'),2)+' GHz'
        if i gt 0 then $ 
            scan_colors[i] = 230L-(i-1L)*long(200L/((n_scans-1L) > 1L))
    endfor

    ; Two rows: R polarization above, L polarization below.
    ; Three columns: linear spectrum, log-log spectrum, spatial scans.
    ; Explicit normalized panel positions reserve the right-hand strip for
    ; legends. !P.REGION cannot be combined with a multi-column !P.MULTI grid.
    !P.MULTI = 0
    device, get_scr=scr, decomposed=0
    window, wincnt, xs=1820, ys=950
    wincnt++

    noerase_plot = 0B
    for mode = 0, 1 do begin
        smode = mode eq 0 ? 'R' : 'L'
        spectra = mode eq 0 ? right : left
        scans = mode eq 0 ? right_sc : left_sc

        if mode eq 0 then begin
            panel_y0 = 0.58
            panel_y1 = 0.93
        endif else begin
            panel_y0 = 0.10
            panel_y1 = 0.45
        endelse

        linear_position = [0.055,panel_y0,0.265,panel_y1]
        log_position    = [0.315,panel_y0,0.525,panel_y1]
        scans_position  = [0.575,panel_y0,0.785,panel_y1]

        spectra_visible = spectra[*,ifreq_plot]
        good = where(finite(spectra_visible), n_good)
        if n_good eq 0 then message, 'No finite values in '+smode+' spectra.'
        spectra_yrange = [min(spectra_visible[good]), $ 
                          max(spectra_visible[good])]
        if spectra_yrange[0] eq spectra_yrange[1] then begin
            dy = (abs(spectra_yrange[0])*1.0d-6) > 1.0d-6
            spectra_yrange = spectra_yrange+[-dy,dy]
        endif

        ; Column 1: spectrum in linear coordinates.
        plot, freqs_plot, spectra[0,ifreq_plot], xra=plot_xrange, $ 
              yra=spectra_yrange, xsty=1, ysty=1, color=black, $ 
              thick=line_thick, title=smode+' spectra, linear', psym=-6, SYMSIZE=0.5, $   
              xtitle='Frequency, GHz', ytitle='Flux density, Jy/arcsec', $ 
              position=linear_position, noerase=noerase_plot
        noerase_plot = 1B
        if n_pos gt 1 then begin
            for i = 1L, n_pos-1L do begin
              oplot, freqs_plot, spectra[i,ifreq_plot], color=pos_colors[i],psym=-6, SYMSIZE=0.5
            endfor
        endif
        ; Column 2: the same spectra with logarithmic frequency and flux axes.
        good_log = where(finite(spectra_visible) and $ 
                         (spectra_visible gt 0), n_good_log)
        if n_good_log gt 0 then begin
            spectra_log_yrange = [min(spectra_visible[good_log]), $ 
                                  max(spectra_visible[good_log])]
            if spectra_log_yrange[0] eq spectra_log_yrange[1] then $ 
                spectra_log_yrange = spectra_log_yrange*[0.9d,1.1d]
        endif else begin
            print, 'WARNING: no positive values in '+smode+' spectra for log plot.'
            spectra_log_yrange = [1.0d-12,1.0d]
        endelse

        plot, freqs_plot, spectra[0,ifreq_plot], xra=plot_xrange, $ 
              yra=spectra_log_yrange, xsty=1, ysty=1, /xlog, /ylog, $ 
              color=black, thick=line_thick, psym=-6, SYMSIZE=0.5, $ 
              title=smode+' spectra, log-log', xtitle='Frequency, GHz', $ 
              ytitle='Flux density, Jy/arcsec', position=log_position, /noerase
        if n_pos gt 1 then begin
           for i = 1L, n_pos-1L do begin
                oplot, freqs_plot, spectra[i,ifreq_plot], color=pos_colors[i], psym=-6, SYMSIZE=0.5
            endfor
        endif
        ; Column 3: selected spatial scans read from the all-frequency scan file.
        scans_visible = reform(scans[*,scan_idx], n_elements(points), n_scans)
        good_scan = where(finite(scans_visible), n_good_scan)
        if n_good_scan eq 0 then message, 'No finite values in '+smode+' scans.'
        scans_yrange = [min(scans_visible[good_scan]),max(scans_visible[good_scan])]
        if scans_yrange[0] eq scans_yrange[1] then begin
            dy = (abs(scans_yrange[0])*1.0d-6) > 1.0d-6
            scans_yrange = scans_yrange+[-dy,dy]
        endif

        plot, points, scans[*,scan_idx[0]], xra=[xlim1,xlim2], yra=scans_yrange, $ 
              xsty=1, ysty=1, color=black, thick=line_thick, $ 
              title=smode+' scans', xtitle='Scan coordinate, arcsec', $ 
              ytitle='Flux density, Jy/arcsec', position=scans_position, /noerase
        if n_scans gt 1 then begin
            for i = 1L, n_scans-1L do $ 
                oplot, points, scans[*,scan_idx[i]], color=scan_colors[i], $ 
                       thick=line_thick
        endif
        for i = 0L, n_pos-1L do $ 
            oplot, [pos[i],pos[i]], scans_yrange,  $ 
                   linestyle=2, thick=1.
    endfor

    ; Global legends in the reserved right-hand strip. The mappings are the
    ; same for R and L, so each legend is drawn only once.
    legend_x = 0.82

    xyouts, legend_x, 0.95, 'Spectrum positions', /normal, $ 
            charsize=charsize_leg
    spu_legend, pos_items, box=0, number=1, linestyle=0, $ 
                thick=line_thick_leg, charsize=charsize_leg, spacing=1.15, $ 
                pspacing=1, colors=pos_colors, position=[legend_x,0.91], $ 
                /normal, /left, /top

    xyouts, legend_x, 0.49, 'Scan frequencies', /normal, $ 
            charsize=charsize_legsc
    spu_legend, scan_items, box=0, number=1, linestyle=0, $ 
                thick=line_thick_legsc, charsize=charsize_legsc, spacing=1.15, $ 
                pspacing=1, colors=scan_colors, position=[legend_x,0.45], $ 
                /normal, /left, /top

    write_png, name_file_out_spectra_scan_png, tvrd(/true)
    print, 'Saved spectra/scans plot: '+name_file_out_spectra_scan_png
    !P.MULTI = old_multi
    !P.POSITION = old_position
    !P.CHARSIZE = old_charsize
end
