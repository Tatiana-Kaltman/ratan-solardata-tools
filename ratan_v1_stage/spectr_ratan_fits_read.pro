;+
; NAME:
;   spectr_ratan_fits_read
;
; PURPOSE:
;   Read one RATAN-600 FITS scan and prepare the frequency-dependent data
;   for the spectra/scans processing pipeline.
;
; INPUT:
;   PATHFNAME    - RATAN-600 FITS file.
;   MIN_FREQ     - lower edge of the requested working frequency range [GHz].
;   MAX_FREQ     - upper edge of the requested working frequency range [GHz].
;   EXCLUDE_FREQ - frequencies to remove completely from further processing
;                  [GHz]. For each requested value, the nearest available FITS
;                  channel is removed. An empty array means no exclusions.
;
; OUTPUT:
;   HDR             - primary FITS header.
;   RAT             - data cube [scan position, polarization, frequency].
;   CDELT1          - spatial sampling from the FITS header.
;   SOLAR_R         - solar radius from the FITS header.
;   CENTR_X         - reference pixel along the scan.
;   FILE_PREF_RATAN - date/time/azimuth prefix used in output file names.
;   EXT3            - frequency-table rows corresponding to WORK_FREQS.
;   WORK_FREQS      - final working frequencies [GHz].
;
; NOTES:
;   The input FITS files are expected to follow the RATAN-600 archive
;   convention used at http://spbf.sao.ru/data/ratan/: the two input planes
;   contain Stokes I and V. The package converts them to the two circular-
;   polarization channels used downstream:
;
;       channel 0 = I + V
;       channel 1 = I - V
;
;   No additional factor 1/2 is applied; this is the convention used by the
;   existing calibration and output routines in this package.
;
;   Frequency metadata and the data cube are always sorted with the same
;   index, so FREQ, TQSUN, KFLUX, and RAT remain aligned.
;-

pro spectr_ratan_fits_read, pathfname, min_freq, max_freq, exclude_freq, $
                            hdr, rat, cdelt1, solar_r, centr_x, $
                            file_pref_ratan, ext3, work_freqs

    ; -------------------------------------------------------------------------
    ; Read the primary data cube and the frequency-dependent FITS table.
    ; -------------------------------------------------------------------------
    rat0 = readfits(pathfname, hdr)
    ext1 = mrdfits(pathfname, 1, hdr1)

    ; Basic metadata used by the rest of the package.
    cdelt1  = fxpar(hdr, 'CDELT1')
    centr_x = fxpar(hdr, 'CRPIX1')
    azim    = fxpar(hdr, 'AZIMUTH')
    solar_r = fxpar(hdr, 'SOLAR_R')

    ; -------------------------------------------------------------------------
    ; Build the standard output-file prefix from observation date/time/azimuth.
    ; -------------------------------------------------------------------------
    date = fxpar(hdr, 'DATE-OBS')
    date = strmid(date, 0, 4) + strmid(date, 5, 2) + strmid(date, 8, 2)

    time = fxpar(hdr, 'TIME-OBS')
    time = strmid(time, 0, 2) + strmid(time, 3, 2) + strmid(time, 6, 2)

    az = strtrim(string(fix(azim)), 2)
    if azim gt 0 then az = '+' + az

    file_pref_ratan = date + '_' + time + '_az' + az

    ; -------------------------------------------------------------------------
    ; Sort all frequency-dependent quantities with exactly the same index.
    ; -------------------------------------------------------------------------
    isort = sort(ext1.freq)
    ext2 = ext1[isort]
    rat_c = double(rat0[*, *, isort])

    ; -------------------------------------------------------------------------
    ; Convert the archive I,V representation to the two circular-polarization
    ; channels used throughout the package.
    ; -------------------------------------------------------------------------
    sz = size(rat_c)
    rat = dblarr(sz[1], 2, sz[3])
    rat[*, 0, *] = rat_c[*, 0, *] + rat_c[*, 1, *]   ; I + V
    rat[*, 1, *] = rat_c[*, 0, *] - rat_c[*, 1, *]   ; I - V

    ; -------------------------------------------------------------------------
    ; Select the requested working frequency range. The nearest available FITS
    ; channels are used for MIN_FREQ and MAX_FREQ.
    ; -------------------------------------------------------------------------
    dummy = min(abs(ext2.freq - min_freq), ifrmin)
    dummy = min(abs(ext2.freq - max_freq), ifrmax)

    if ifrmin gt ifrmax then begin
        itmp = ifrmin
        ifrmin = ifrmax
        ifrmax = itmp
    endif

    ext3 = ext2[ifrmin:ifrmax]
    rat = rat[*, *, ifrmin:ifrmax]
    work_freqs = ext3.freq

    ; -------------------------------------------------------------------------
    ; Remove explicitly excluded channels before calibration or any subsequent
    ; processing. Each requested frequency removes the nearest available channel
    ; within the current working range.
    ; -------------------------------------------------------------------------
    if n_elements(exclude_freq) gt 0 then begin
        keep = bytarr(n_elements(work_freqs)) + 1B
        for ie = 0L, n_elements(exclude_freq) - 1 do begin
            fbad = double(exclude_freq[ie])
            if finite(fbad) then begin
                if (fbad ge min(work_freqs)) and (fbad le max(work_freqs)) then begin
                    dummy = min(abs(work_freqs - fbad), ibad)
                    print, 'Excluding frequency: requested = ', fbad, $
                           ' GHz, actual channel = ', work_freqs[ibad], ' GHz'
                    keep[ibad] = 0B
                endif
            endif
        endfor

        good = where(keep eq 1B, n_good)

        if n_good eq 0 then   message, 'All working frequency channels were excluded.'

        rat = rat[*, *, good]
        ext3 = ext3[good]
        work_freqs = ext3.freq

    endif

end
