;+
; NAME:
;   asu_dyn_smooth_RATAN_combined
;
; PURPOSE:
;   Smooth one- to three-dimensional RATAN-600 quiet-Sun scans. The scan
;   coordinate must be the first array dimension. All helper functions used
;   by the algorithm are included in this file.
;
; CALL:
;   smoo = asu_dyn_smooth_RATAN_combined(scan, step, $
;                              down=down, $
;                              slit_vert=slit_vert, $
;                              slit_horz=slit_horz, $
;                              symm=symm, $
;                              lim_top=lim_top, $
;                              lim_edge=lim_edge, $
;                              method=method)
;
; REQUIRED INPUTS:
;   scan   - RATAN scan. The first dimension is the scan coordinate; the
;            remaining dimensions are arbitrary.
;   step   - scan step in arcseconds.
;
; OPTIONAL KEYWORDS:
;   method     - smoothing method 1 or 2; default is 1.
;   slit_vert  - vertical slit as a fraction of the scan maximum;
;                default is 0.2 for method 1 and 0.4 for method 2.
;   slit_horz  - horizontal slit in arcseconds; default is 900.
;   lim_top    - relative intensity threshold used for the downward
;                correction; default is 0.8.
;   lim_edge   - adjustment toward the lower envelope; default is 0.9.
;   down       - number of downward-correction iterations; default is 1.
;   symm       - if set, require a symmetric background.
;
; RETURN VALUE:
;   Smoothed scans with the same three-dimensional working layout as the
;   original ASU implementation.
;
; AUTHOR:
;   Alexey G. Stupishin, Saint Petersburg State University, 2021-2023.
;   mailto:agstup@yandex.ru
;
; This combined file packages the original ASU helper routines together for
; distribution with ratan-solardata-tools.
;-


; ---------------------------------------------------------------------------
; Method 1: local quadratic approximation inside the permitted vertical and
; horizontal slits.
; ---------------------------------------------------------------------------
function asu_dyn_smooth_m1, scan, half_slit_vert, half_slit_horz

dw = fix(half_slit_horz)
n = n_elements(scan)

smoo = scan

I0 = scan[0]
from = 0
to = 0
for k = 0, n-1 do begin
    if scan[k] ge I0-half_slit_vert && scan[k] le I0+half_slit_vert then $
        to = k $
    else $
        break
endfor
pos = fix((to+from)/2d)

for k = pos, n-1 do begin
    from = k
    to = k

    for t = k-1, fix(max([0, k-dw])), -1 do begin
        if scan[t] ge scan[k]-half_slit_vert && $
           scan[t] le scan[k]+half_slit_vert then $
            from = t $
        else $
            break
    endfor

    for t = k+1, fix(min([n-1, k+dw])) do begin
        if scan[t] ge scan[k]-half_slit_vert && $
           scan[t] le scan[k]+half_slit_vert then $
            to = t $
        else $
            break
    endfor

    if to-from gt 2 then begin
        res = poly_fit(indgen(to-from+1), scan[from:to], 2, yfit=yfit)
        smoo[k] = yfit[k-from]
    endif
endfor

return, smoo
end


; ---------------------------------------------------------------------------
; Method 2: alternative local quadratic approximation.
; ---------------------------------------------------------------------------
function asu_dyn_smooth_m2, scan, half_slit_vert, half_slit_horz

dh = fix(half_slit_vert)
dw = fix(half_slit_horz)
n = n_elements(scan)

smoo = scan

for k = 3, n-4 do begin
    left = max([0, k-dw])
    right = min([n-1, k+dw])
    idx = where(scan[left:right] ge scan[k]-dh and $
                scan[left:right] le scan[k]+dh, count) + left

    if count gt 1 then begin
        dn = idx[1:count-1] - idx[0:count-2]
        idx2_of_k = where(idx eq k, count2)

        if idx2_of_k le 1 then begin
            s1 = k
        endif else begin
            idx_gap = where(dn[0:idx2_of_k-1] ne 1, count3)
            if count3 eq 0 then $
                s1 = idx[0] $
            else $
                s1 = idx[idx_gap[-1]+1]
        endelse

        if idx2_of_k ge n_elements(idx)-2 then begin
            s2 = k
        endif else begin
            idx_gap = where(dn[idx2_of_k+1:-1] ne 1, count4)
            if count4 eq 0 then $
                s2 = idx[-1] $
            else $
                s2 = idx[idx_gap[0]+idx2_of_k+1]
        endelse

        if s2-s1 gt 2 then begin
            res = poly_fit(indgen(s2-s1+1), scan[s1:s2], 2, yfit=yfit)
            smoo[k] = yfit[k-s1]
        endif
    endif
endfor

return, smoo
end


; ---------------------------------------------------------------------------
; Dispatch to smoothing method 1 or 2.
; ---------------------------------------------------------------------------
function asu_dyn_smooth, scan, half_slit_vert, half_slit_horz, method=method

if n_elements(method) eq 0 then method = 1
if (method ne 1) and (method ne 2) then message, 'METHOD must be 1 or 2.'

if method eq 1 then $
    return, asu_dyn_smooth_m1(scan, half_slit_vert, half_slit_horz) $
else $
    return, asu_dyn_smooth_m2(scan, half_slit_vert, half_slit_horz)

end


; ---------------------------------------------------------------------------
; Move the smoothed curve toward the lower envelope.
; ---------------------------------------------------------------------------
function asu_dyn_smooth_down, scan, smoo, half_slit_vert, half_slit_horz, $
                              lim_top, lim_edge, method=method

idx = where(scan gt max(scan)*lim_top, n_idx)
if n_idx eq 0 then return, smoo

scan_up = scan[idx]
smoo_up = smoo[idx]
excess = smoo_up/scan_up

idx_down = where(excess gt 1.0, n_down)
if n_down le 1 then return, smoo
downs = excess[idx_down]

hist = histogram(downs, nbins=10, locations=edges)
cumsum = total(hist, /cumulative)
idx = where(cumsum ge total(hist)*lim_edge, n_idx)
if n_idx eq 0 then return, smoo

smoo_down = smoo/edges[idx[0]]

idx = where(smoo_down gt scan, n_idx)
if n_idx gt 0 then smoo_down[idx] = scan[idx]

return, asu_dyn_smooth(smoo_down, half_slit_vert, half_slit_horz, $
                       method=method)
end


; ---------------------------------------------------------------------------
; Find the symmetry center by correlation with the reversed scan.
; ---------------------------------------------------------------------------
function asu_find_symm_center, v

n = n_elements(v)
nres = 2*n-1

res = dblarr(nres)
w = dblarr(3*n-2)
w[n-1:2*n-2] = reverse(v)

for k = 0, nres-1 do begin
    res[k] = total(v*w[2*n-2-k:3*n-3-k])
endfor

m = max(res, im)
return, fix(im/2)
end


; ---------------------------------------------------------------------------
; Construct and smooth a symmetric version of the scan.
; ---------------------------------------------------------------------------
function asu_dyn_smooth_symm, scan, smoo, Imod, half_slit_vert, $
                              half_slit_horz, method=method

im = asu_find_symm_center(smoo)

Imod = scan
for k = 0, im-1 do begin
    sym = 2*im-k
    if sym lt n_elements(smoo) then begin
        Imod[k] = min([scan[k], scan[sym]])
        Imod[sym] = Imod[k]
    endif
endfor

return, asu_dyn_smooth(Imod, half_slit_vert, half_slit_horz, method=method)
end


; ---------------------------------------------------------------------------
; Public function. It must remain the last routine in this file so that IDL
; automatic compilation finds and compiles all helper functions above it.
; ---------------------------------------------------------------------------
function asu_dyn_smooth_RATAN_combined, scan, step, down=down, $
                              slit_vert=slit_vert, slit_horz=slit_horz, $
                              symm=symm, lim_top=lim_top, $
                              lim_edge=lim_edge, method=method

if n_elements(method) eq 0 then method = 1
if (method ne 1) and (method ne 2) then message, 'METHOD must be 1 or 2.'
if n_elements(down) eq 0 then down = 1
if n_elements(slit_vert) eq 0 then slit_vert = method eq 1 ? 0.2 : 0.4
if n_elements(slit_horz) eq 0 then slit_horz = 900
if n_elements(lim_top) eq 0 then lim_top = 0.8
if n_elements(lim_edge) eq 0 then lim_edge = 0.9

down = fix(0 > down < 10)
slit_vert = 0.01 > slit_vert < 0.99
slit_horz = 10 > slit_horz < 3000
lim_top = 0.01 > lim_top < 0.99
lim_edge = 0 > lim_edge < 0.99

sz0 = size(scan)
sz = [3, 1, 1, 1]
sz[1:sz0[0]] = sz0[1:sz0[0]]
smoo = dblarr(sz[1], sz[2], sz[3])

for k = 0, sz[2]-1 do begin
    for m = 0, sz[3]-1 do begin
        intensity = scan[*,k,m]
        intensity[where(intensity le 0, /null)] = 1d-3

        half_slit_vert = slit_vert*max(intensity)/2
        half_slit_horz = fix(slit_horz/step)

        smt = asu_dyn_smooth(intensity, half_slit_vert, half_slit_horz, $
                             method=method)
        Imod = intensity

        for t = 1, down do begin
            smt = asu_dyn_smooth_down(Imod, smt, half_slit_vert, $
                                      half_slit_horz, lim_top, lim_edge, $
                                      method=method)
            if keyword_set(symm) then $
                smt = asu_dyn_smooth_symm(Imod, smt, Imod, half_slit_vert, $
                                           half_slit_horz, method=method)
        endfor

        smoo[*,k,m] = smt
    endfor
endfor

return, smoo
end
