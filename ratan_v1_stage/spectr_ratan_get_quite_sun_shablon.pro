function spectr_ratan_get_quite_sun_shablon, xr, rat, work_freqs, gra1, gra2, $ 
    qs_template_name, wincnt, prefix, fnum, plot_freqs, trace=trace

; Quiet-Sun profile from a precomputed RATAN template.
; The template is created separately by qs_shablon.pro and must contain:
;   shabl, work_freqs_shabl, xr2
; Optionally it can also contain:
;   name, smoothing
;
; The same quiet-Sun profile is used for both polarizations.

spectr_plot_settings

if qs_template_name eq '' then message, 'qs_template_name must point to a quiet-Sun template SAV file.'
if file_test(qs_template_name) eq 0 then message, 'Quiet-Sun template file not found: '+qs_template_name

restore, qs_template_name

if n_elements(shabl) eq 0 then message, 'Template does not contain SHABL.'
if n_elements(work_freqs_shabl) eq 0 then message, 'Template does not contain WORK_FREQS_SHABL.'
if n_elements(xr2) eq 0 then message, 'Template does not contain XR2.'

n_freq = n_elements(work_freqs)
quiet_sun = dblarr(n_elements(xr), 2, n_freq)

for ifreq = 0, n_freq-1 do begin
    ff = min(abs(work_freqs_shabl - work_freqs[ifreq]), ifreq_shabl)
    qs_level = shabl[*,0,ifreq_shabl]
    qsun = interpol(qs_level, xr2, xr)
    quiet_sun[*,0,ifreq] = qsun
    quiet_sun[*,1,ifreq] = qsun
endfor

; Diagnostic plots: observed scan, template, residual, and AR boundaries.
if keyword_set(trace) then begin
    black=0 & red=200 & blue=100 & green=40
    loadct, 12
    device, get_scr=scr, decomposed=0

    num_selected_freq = n_elements(plot_freqs)
    n_sl = lonarr(num_selected_freq)
    for i = 0L, num_selected_freq-1L do begin
        dummy = min(abs(work_freqs-plot_freqs[i]), ifr)
        n_sl[i] = ifr
    endfor
    n_pages = long((num_selected_freq+8L)/9L)

    item_dat = ['scan','other polarization','QS template','AR residual']
    color_dat = [black,green,red,blue]

    for j = 0, 1 do begin
        if j eq 0 then IV='R' else IV='L'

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
                plot, xr, rat[*,j,ifreq], xra=[-1200,1200], xsty=1, $ 
                      linestyle=0, color=black, thick=1.0, title=title, $ 
                      xtitle='Scan coordinate, arcsec', $ 
                      ytitle='Flux density, Jy/arcsec'

                ; Show the other polarization for comparison.
                if j eq 0 then $ 
                    oplot, xr, rat[*,1,ifreq], color=green, thick=1.0 $ 
                else $ 
                    oplot, xr, rat[*,0,ifreq], color=green, thick=1.0

                region_scan_shabl = rat[gra1:gra2,j,ifreq] - $ 
                                     quiet_sun[gra1:gra2,j,ifreq]
                oplot, xr, quiet_sun[*,j,ifreq], color=red, thick=2.5
                oplot, xr[gra1:gra2], region_scan_shabl, color=blue, thick=1.5

                xlin = [xr[gra1],xr[gra1]]
                ylin = [0,max(rat[*,j,ifreq])]
                oplot, xlin, ylin, color=green, thick=2.5
                oplot, [xr[gra2],xr[gra2]], ylin, color=green, thick=2.5

                if ip eq first_panel then $ 
                    spu_legend, item_dat, box=0, number=1, $ 
                        linestyle=[0,0,0,0], thick=[1.0,1.0,2.5,1.5], $ 
                        charsize=1.3, spacing=1.3, pspacing=1, $ 
                        colors=color_dat, /right
            endfor

            if n_pages eq 1 then begin
                png_name = prefix+'_qs_shabl_and_scans_'+IV+'.png'
            endif else begin
                page_tag = strtrim(string(ipage+1L, format='(I2.2)'),2)
                png_name = prefix+'_qs_shabl_and_scans_'+IV+'_'+page_tag+'.png'
            endelse
            write_png, png_name, tvrd(/true)
            print, 'Saved quiet-Sun template comparison: '+png_name
        endfor
    endfor
    !p.multi = [0,1,1]
endif

; Record which observations and smoothing parameters were used to build the template.
name_file_out_shablon_fits = prefix+'_name_shablon_fits.dat'
openw, fnum, name_file_out_shablon_fits
if n_elements(name) gt 0 then printf, fnum, name
if n_elements(smoothing) gt 0 then printf, fnum, 'smoothing ', smoothing
close, fnum
fnum++

return, quiet_sun
end
