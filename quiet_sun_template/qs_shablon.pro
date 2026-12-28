; Create a quiet-Sun template from a set of calibrated RATAN FITS scans.
;
; For each FITS file the two calibrated polarizations are averaged first.
; Then, at every scan coordinate and frequency, the lower envelope across
; all observations containing that frequency is taken. The result is smoothed
; with asu_dyn_smooth_RATAN_combined and saved for use by
; spectr_ratan_get_quite_sun_shablon.pro.
;
; MIN_FREQ and MAX_FREQ are optional. If omitted, all available frequencies
; are used. Input files may contain different subsets of frequency channels.
; No interpolation in frequency is performed: every template channel is built
; only from observations that contain a matching channel.
;
; Example:
;   qs_shablon, 'C:\data\qs_fits\', 'C:\data\qs_template\'
;
; Example with optional limits and smoothing parameters:
;   qs_shablon, 'C:\data\qs_fits\', 'C:\data\qs_template\', $
;               min_freq=3.0, max_freq=18.0, $
;               slit_vert=0.25, lim_top=0.8, lim_edge=0.85, down=2, $
;               plot_min_freq=3.0, plot_max_freq=18.0, plot_freq_step=1.0

pro qs_shablon, fpath, outdir, $
    min_freq=min_freq, max_freq=max_freq, template_file=template_file, $
    slit_vert=slit_vert, slit_horz=slit_horz, $
    lim_top=lim_top, lim_edge=lim_edge, $
    down=down, symm=symm, method=method, $
    plot_min_freq=plot_min_freq, plot_max_freq=plot_max_freq, $
    plot_freq_step=plot_freq_step

spectr_plot_settings
black=0 & red=200 & green=40
device, get_scr=scr, decomposed=0

if n_elements(fpath) eq 0 then message, 'Input FITS directory FPATH is required.'
if n_elements(outdir) eq 0 then message, 'Output directory OUTDIR is required.'
if fpath eq '' then message, 'Input FITS directory FPATH is required.'
if outdir eq '' then message, 'Output directory OUTDIR is required.'

; The full available frequency range is used unless limits are supplied.
if n_elements(min_freq) eq 0 then min_freq = 0.0d
if n_elements(max_freq) eq 0 then max_freq = 1.0d6

; Explicit smoothing defaults. They are also recorded in the output SAV file.
if n_elements(method) eq 0 then method = 1L
if (method ne 1) and (method ne 2) then message, 'METHOD must be 1 or 2.'
if n_elements(down) eq 0 then down = 1L
if n_elements(slit_vert) eq 0 then slit_vert = method eq 1 ? 0.2d : 0.4d
if n_elements(slit_horz) eq 0 then slit_horz = 900.0d
if n_elements(lim_top) eq 0 then lim_top = 0.8d
if n_elements(lim_edge) eq 0 then lim_edge = 0.9d
if n_elements(symm) eq 0 then symm = 0B

file_mkdir, outdir
name = file_search(filepath('*.fits', root_dir=fpath), count=iname)
if iname eq 0 then message, 'No FITS files found in: '+fpath
name = name[sort(name)]

print, 'Input FITS files ('+strtrim(string(iname),2)+'):'
for j = 0L, iname-1L do print, '  '+name[j]

; By default, output filenames begin with the date from the first FITS file.
date_tag = strmid(file_basename(name[0]), 0, 8)
if n_elements(template_file) eq 0 then $
    template_file = filepath(date_tag+'_template_qs_sun.sav', root_dir=outdir)
if template_file eq '' then $
    template_file = filepath(date_tag+'_template_qs_sun.sav', root_dir=outdir)
png_root = filepath(date_tag+'_template', root_dir=outdir)

parset = { $
    otzentra:0.3, $      ; RSun
    cal_freq:10.3, $     ; GHz
    cal_by:'Int', $
    method:'', $
    x_from:-1000., $
    x_to:-400., $
    pts_by:'Int', $
    units:'Jy' $
}

exclude_freq = []
freq_tolerance = 1.0d-6

; ---------------------------------------------------------------------------
; First pass: collect the union of available frequencies and define the
; spatial reference grid from the first observation.
; ---------------------------------------------------------------------------
for j = 0, iname-1 do begin

    pathfname = name[j]
    spectr_ratan_fits_read, pathfname, min_freq, max_freq, exclude_freq, $
                            hdr, rat, cdelt1, solar_r, centr_x, $
                            file_pref_ratan, ext3, work_freqs

    if j eq 0 then begin
        all_freqs = double(work_freqs)
        sz = size(rat)
        shift = 0.0d
        xint = (findgen(sz[1]) + shift - centr_x) * cdelt1
        nx = n_elements(xint)
        step_ref = cdelt1
    endif else begin
        all_freqs = [all_freqs, double(work_freqs)]
    endelse

endfor

; Merge equal frequency channels. Small floating-point differences below
; FREQ_TOLERANCE are treated as the same channel.
all_freqs = all_freqs[sort(all_freqs)]
work_freqs_ref = dblarr(n_elements(all_freqs))
nfreq = 0L

for i = 0L, n_elements(all_freqs)-1L do begin
    if nfreq eq 0 then begin
        work_freqs_ref[0] = all_freqs[i]
        nfreq = 1L
    endif else if abs(all_freqs[i] - work_freqs_ref[nfreq-1L]) gt freq_tolerance then begin
        work_freqs_ref[nfreq] = all_freqs[i]
        nfreq++
    endif
endfor

work_freqs_ref = work_freqs_ref[0:nfreq-1L]

; Missing frequency channels remain NaN for the corresponding observation.
rat_all = dblarr(iname, nx, nfreq)
rat_all[*] = !values.d_nan
n_scans_per_freq = lonarr(nfreq)

; ---------------------------------------------------------------------------
; Second pass: calibrate every observation and place its available channels
; onto the common frequency list. Spatial interpolation is performed only.
; ---------------------------------------------------------------------------
for j = 0, iname-1 do begin

    pathfname = name[j]
    spectr_ratan_fits_read, pathfname, min_freq, max_freq, exclude_freq, $
                            hdr, rat, cdelt1, solar_r, centr_x, $
                            file_pref_ratan, ext3, work_freqs

    shift = 0.0d
    sz = size(rat)
    xr = (findgen(sz[1]) + shift - centr_x) * cdelt1

    dummy = min(abs(work_freqs - parset.cal_freq), ifreq_cal)
    spectr_ratan_calibration, parset.cal_by, xr, rat, work_freqs, $
                              ext3.tqsun, ext3.kflux, solar_r/cdelt1, $
                              centr_x, parset.otzentra, ifreq_cal, imin

    ; Quiet Sun is assumed to be unpolarized after calibration.
    rat_mean = reform(0.5d * (rat[*,0,*] + rat[*,1,*]), sz[1], sz[3])

    for ifr = 0L, n_elements(work_freqs)-1L do begin
        dummy = min(abs(work_freqs_ref - work_freqs[ifr]), ifr_ref)
        if abs(work_freqs_ref[ifr_ref] - work_freqs[ifr]) le freq_tolerance then begin
            rat_all[j,*,ifr_ref] = interpol(rat_mean[*,ifr], xr, xint)
            n_scans_per_freq[ifr_ref]++
        endif
    endfor

    print, fxpar(hdr,'DATE-OBS'), ' j=', j

endfor

; Report the number of observations contributing to every frequency.
for ifr = 0L, nfreq-1L do begin
    print, 'Frequency ', work_freqs_ref[ifr], ' GHz: ', $
           n_scans_per_freq[ifr], ' of ', iname, ' scans used'
    if n_scans_per_freq[ifr] eq 1 then $
        print, 'WARNING: Frequency ', work_freqs_ref[ifr], $
               ' GHz is present in only one input scan.'
endfor

; Lower envelope over all observations that contain each frequency.
template_qs_sun = dblarr(nx, 1, nfreq)
for k = 0L, nx-1L do begin
    for ifr = 0L, nfreq-1L do begin
        values = rat_all[*,k,ifr]
        good = where(finite(values), n_good)
        if n_good gt 0 then $
            template_qs_sun[k,0,ifr] = min(values[good]) $
        else $
            template_qs_sun[k,0,ifr] = !values.d_nan
    endfor
endfor

; Smooth the lower envelope using Alexey G. Stupishin's RATAN smoother.
smoo = asu_dyn_smooth_RATAN_combined(template_qs_sun, step_ref, $
                            down=down, slit_vert=slit_vert, $
                            slit_horz=slit_horz, symm=symm, $
                            lim_top=lim_top, lim_edge=lim_edge, method=method)

smoothing = 'asu_dyn_smooth_RATAN_combined: method=' + strtrim(string(method),2) + $
            ', slit_vert=' + strtrim(string(slit_vert),2) + $
            ', slit_horz=' + strtrim(string(slit_horz),2) + $
            ', lim_top=' + strtrim(string(lim_top),2) + $
            ', lim_edge=' + strtrim(string(lim_edge),2) + $
            ', down=' + strtrim(string(down),2) + $
            ', symm=' + strtrim(string(keyword_set(symm)),2)

; ---------------------------------------------------------------------------
; Diagnostic plots. By default, display up to nine available frequencies,
; distributed across the full frequency range. PLOT_MIN_FREQ,
; PLOT_MAX_FREQ, and PLOT_FREQ_STEP are in GHz. Requested frequencies are
; matched to the nearest available channels. At most nine panels are placed
; on one PNG page.
; ---------------------------------------------------------------------------
plot_lo = min(work_freqs_ref)
plot_hi = max(work_freqs_ref)
if n_elements(plot_min_freq) ne 0 then plot_lo = double(plot_min_freq)
if n_elements(plot_max_freq) ne 0 then plot_hi = double(plot_max_freq)

if plot_lo gt plot_hi then begin
    plot_swap = plot_lo
    plot_lo = plot_hi
    plot_hi = plot_swap
endif

plot_candidates = where((work_freqs_ref ge plot_lo) and $
                        (work_freqs_ref le plot_hi), n_plot_candidates)
if n_plot_candidates eq 0 then $
    message, 'No template frequencies in the requested plotting range.'

if n_elements(plot_freq_step) ne 0 then begin
    plot_step = double(plot_freq_step)
    if plot_step le 0 then message, 'PLOT_FREQ_STEP must be positive.'

    n_targets = long(floor((plot_hi-plot_lo)/plot_step)) + 1L
    target_freqs = plot_lo + dindgen(n_targets)*plot_step
    plot_idx = lonarr(n_targets)
    n_plot = 0L

    for it = 0L, n_targets-1L do begin
        dummy = min(abs(work_freqs_ref[plot_candidates] - target_freqs[it]), $
                    i_near)
        idx_near = long(plot_candidates[i_near])

        is_new = 1B
        if n_plot gt 0 then begin
            if total(plot_idx[0:n_plot-1L] eq idx_near) gt 0 then is_new = 0B
        endif

        if is_new then begin
            plot_idx[n_plot] = idx_near
            n_plot++
        endif
    endfor

    if n_plot eq 0 then message, 'No frequencies selected for plotting.'
    plot_idx = plot_idx[0:n_plot-1L]

endif else begin
    ; Without an explicit step, select no more than nine actual channels.
    n_plot = 9L < n_plot_candidates
    if n_plot eq 1 then begin
        plot_idx = [long(plot_candidates[0])]
    endif else begin
        local_idx = long(round(dindgen(n_plot)*double(n_plot_candidates-1L) / $
                               double(n_plot-1L)))
        plot_idx = long(plot_candidates[local_idx])
    endelse
endelse

print, 'Frequencies plotted [GHz]: ', work_freqs_ref[plot_idx]

item_dat = ['input scans', 'lower envelope', 'smoothed template']
color_dat = [black, green, red]
n_pages = long((n_plot + 8L)/9L)

for ipage = 0L, n_pages-1L do begin
    first_panel = 9L*ipage
    last_panel = (first_panel + 8L) < (n_plot-1L)

    !p.multi = [0,1,1]
    window, 1, xs=1800, ys=1000
    erase
    !p.multi = [0,3,3]

    for ip = first_panel, last_panel do begin
        ifr = plot_idx[ip]
        first_scan = -1L

        for j = 0L, iname-1L do begin
            if finite(rat_all[j,0,ifr]) then begin
                first_scan = j
                break
            endif
        endfor

        if first_scan ge 0 then begin
            title = strtrim(string(work_freqs_ref[ifr], format='(F7.3)'),2) + $
                    ' GHz, '+strtrim(string(n_scans_per_freq[ifr]),2) + '/' + $
                    strtrim(string(iname),2)+' scans'

            ; Use the exact coordinate range and include every finite value
            ; drawn in this panel in the vertical range.
            panel_values = [reform(rat_all[*,*,ifr], iname*nx), $
                            reform(template_qs_sun[*,0,ifr]), $
                            reform(smoo[*,0,ifr])]
            panel_good = where(finite(panel_values), n_panel_good)
            if n_panel_good eq 0 then $
                message, 'No finite values for diagnostic plot.'

            panel_yrange = [min(panel_values[panel_good]), $
                            max(panel_values[panel_good])]
            if panel_yrange[0] eq panel_yrange[1] then begin
                panel_delta = (abs(panel_yrange[0])*1.0d-6) > 1.0d-6
                panel_yrange = panel_yrange + [-panel_delta, panel_delta]
            endif

            plot, xint, reform(rat_all[first_scan,*,ifr]), color=black, $
                  title=title, xtitle='Scan coordinate, arcsec', $
                  ytitle='Flux density, Jy/arcsec', charsize=3.0, $
                  xrange=[min(xint), max(xint)], xstyle=1, $
                  yrange=panel_yrange, ystyle=1, $
                  xmargin=[8,2], ymargin=[5,3]

            for j = 0L, iname-1L do begin
                if (j ne first_scan) and finite(rat_all[j,0,ifr]) then $
                    oplot, xint, reform(rat_all[j,*,ifr]), color=black
            endfor

            oplot, xint, reform(template_qs_sun[*,0,ifr]), $
                   color=green, thick=2
            oplot, xint, reform(smoo[*,0,ifr]), color=red, thick=2

            if ip eq first_panel then $
                 spu_legend, item_dat, box=0, number=2, $
                            linestyle=[0,0,0], thick=1.5, $
                            charsize=1.3, spacing=1.3, pspacing=1, $
                            colors=color_dat, /right            
            endif
    endfor

    if n_pages eq 1 then begin
        png_file = png_root+'.png'
    endif else begin
        page_tag = strtrim(string(ipage+1L, format='(I2.2)'),2)
        png_file = png_root+'_'+page_tag+'.png'
    endelse

    write_png, png_file, tvrd(/true)
    print, 'Saved diagnostic plot: '+png_file
endfor

!p.multi = [0,1,1]

work_freqs_shabl = work_freqs_ref
xr2 = xint
shabl = smoo

save, filename=template_file, shabl, work_freqs_shabl, xr2, name, smoothing, $
      n_scans_per_freq

end
