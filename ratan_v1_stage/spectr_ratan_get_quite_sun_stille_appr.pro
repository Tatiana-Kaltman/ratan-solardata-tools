function spectr_ratan_get_quite_sun_stille_appr, prefix, xr, rat, work_freqs, $ 
    gra1, gra2, isRLcal, otzentra, ifreq_cal, tqsun, kflux, wincnt, $ 
    plot_freqs, fitstille, exclude_freq, trace=trace
 ; Frequency-grid compatibility is checked when the quiet-Sun FITS file is read.
;pathfname='20120707_121751_sun+14_out.fits';  stille day
;pathfname='20180705_121812_sun+0_out.fits'
;pathfname='20191218_121000_sun+0_out.fits'  ;  stille day
min_freq=min(work_freqs)
max_freq=max(work_freqs)
spectr_ratan_fits_read, fitstille, min_freq, max_freq, exclude_freq, $ ; in
    hdr_stil, rat_stil, cdelt1, solar_r, centr_x, file_pref_ratan, $ ; out
    ext_stil, work_freqs_stil
sz = size(rat_stil)
;shift  ?
shift=0.
xr2 = (findgen(sz[1])+shift-centr_x)*cdelt1 ; arcsec
 ; Recalibration of the quiet-Sun reference scan.
;wincnt = 0
;spectr_ratan_calibration, isRLcal, xr2, rat_stil, work_freqs_stil, ext_stil.tqsun, ext_stil.kflux, solar_r/cdelt1, centr_x, otzentra $ ; in

solar_rx=solar_r/cdelt1
r1x=round(centr_x-solar_rx*otzentra)
r2x=round(centr_x+solar_rx*otzentra)

coef = 0.5d
ff = min(abs(work_freqs_stil-work_freqs[ifreq_cal]), ifreq_cal_stil)
vs = rat_stil(r1x:r2x,0,ifreq_cal_stil) + $ 
     rat_stil(r1x:r2x,1,ifreq_cal_stil) 
quiet_point=min(vs, imin)
imin=fix(imin+centr_x-solar_rx*otzentra)


n_freq = n_elements(work_freqs)
quiet_sun = dblarr(n_elements(xr), 2, n_freq)
rat_qs=fltarr(sz(1),2,n_freq); for  check plot

for ifreq = 0,n_freq-1,1 DO BEGIN
    ;rfrom = rat(gra1,0,ifreq) + rat(gra1,1,ifreq)
    ;rto =   rat(gra2,0,ifreq) + rat(gra2,1,ifreq)

xlim1=xr(gra1)
xlim2=xr(gra2)    
ff=min(abs(xr2-xlim1),gra1_stil)
ff=min(abs(xr2-xlim2),gra2_stil)
 ; Find the closest quiet-Sun frequency to the current working frequency.
ff=min(abs(work_freqs_stil - work_freqs(ifreq)),ifreq_stil)

 ; Recalibrate the reference scan to the calibration scale of the working scan.
if rat_stil(imin,0,ifreq_stil) eq 0 then rat_stil(*,0,ifreq_stil)=0 else $
    rat_stil(*,0,ifreq_stil)=(rat_stil(*,0,ifreq_stil)*tqsun[ifreq]*kflux[ifreq]/rat_stil(imin,0,ifreq_stil)) * coef
if rat_stil(imin,1,ifreq_stil) eq 0 then rat_stil(*,1,ifreq_stil)=0 else $
    rat_stil(*,1,ifreq_stil)=(rat_stil(*,1,ifreq_stil)*tqsun[ifreq]*kflux[ifreq]/rat_stil(imin,1,ifreq_stil)) * coef


;if rat_stil(imin,0,ifreq_stil) eq 0 then rat_stil(*,0,ifreq_stil)=0 else $
;    rat_stil(*,0,ifreq_stil)=(rat_stil(*,0,ifreq_stil)*tqsun[ifreq]/rat_stil(imin,0,ifreq_stil)) * coef
;if rat_stil(imin,1,ifreq_stil) eq 0 then rat_stil(*,1,ifreq_stil)=0 else $
;    rat_stil(*,1,ifreq_stil)=(rat_stil(*,1,ifreq_stil)*tqsun[ifreq]/rat_stil(imin,1,ifreq_stil)) * coef



rat_qs(*,1,ifreq)=rat_stil(*,1,ifreq_stil) ; for  check plot 
rat_qs(*,0,ifreq)=rat_stil(*,0,ifreq_stil) ; for  check plot

 ; Average calibrated R/L channels before fitting.
 ; The quiet Sun is represented by one common profile for both polarizations.
rat_stil_mean = 0.5d * (rat_stil(*,0,ifreq_stil) + rat_stil(*,1,ifreq_stil))

a=POLY_FIT(xr2[gra1_stil:gra2_stil],rat_stil_mean[gra1_stil:gra2_stil],2)
qs_level=a[0]+a[1]*xr2[gra1_stil:gra2_stil]+a[2]*(xr2[gra1_stil:gra2_stil])^2
qsun=INTERPOL(qs_level, xr2[gra1_stil:gra2_stil], xr[gra1:gra2])
quiet_sun(gra1:gra2, 0, ifreq)=qsun
quiet_sun(gra1:gra2, 1, ifreq)=qsun
endfor

fr_slct=[plot_freqs]
if keyword_set(trace) then begin
    ratan_plot_qs_level_by_stille, prefix, xlim1, xlim2, gra1, gra2, fr_slct, $
        work_freqs, xr, xr2, rat, rat_qs, quiet_sun, wincnt
endif
                               
return, quiet_sun

end
