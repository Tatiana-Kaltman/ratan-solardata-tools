;+
; NAME:
;   spectr_ratan_select_plot_freqs
;
; PURPOSE:
;   Select actual FITS channels for multi-panel diagnostic plots.
;   This selection affects plots only and never changes the processed data.
;
; NOTES:
;   If REQUESTED_FREQS contains positive finite values, each requested value
;   is matched to the nearest available channel. This explicit list takes
;   priority over the range parameters.
;
;   If REQUESTED_FREQS is empty, PLOT_MIN_FREQ, PLOT_MAX_FREQ, and
;   PLOT_FREQ_STEP are used. With PLOT_FREQ_STEP <= 0, no more than nine
;   channels are distributed across the requested interval. With a positive
;   step, every requested target is matched to the nearest available channel.
;   Plotting routines split more than nine panels across several PNG files.
;-
function spectr_ratan_select_plot_freqs, work_freqs, requested_freqs, $ 
    plot_min_freq, plot_max_freq, plot_freq_step, quiet=quiet

    n_work_freqs = n_elements(work_freqs)
    if n_work_freqs eq 0 then message, 'No frequencies are available for plotting.'
    freqs = double(reform(work_freqs, n_work_freqs))

    ; Explicit frequency list. Invalid and non-positive entries are ignored.
    if n_elements(requested_freqs) gt 0 then begin
        requested = double(reform(requested_freqs, n_elements(requested_freqs)))
        requested_idx = where((finite(requested) ne 0) and $ 
                              (requested gt 0), n_requested)
    endif else begin
        n_requested = 0L
    endelse

    if n_requested gt 0 then begin
        requested = requested[requested_idx]
        selected_idx = lonarr(n_requested)
        n_selected = 0L

        for it = 0L, n_requested-1L do begin
            dummy = min(abs(freqs-requested[it]), idx_near)
            idx_near = long(idx_near)

            is_new = 1B
            if n_selected gt 0 then begin
                if total(selected_idx[0:n_selected-1L] eq idx_near) gt 0 then $ 
                    is_new = 0B
            endif
            if is_new then begin
                selected_idx[n_selected] = idx_near
                n_selected++
            endif
        endfor

        selected_idx = selected_idx[0:n_selected-1L]
        plot_freqs = freqs[selected_idx]
        if keyword_set(quiet) eq 0 then $ 
            print, 'Frequencies plotted [GHz]: ', plot_freqs
        return, plot_freqs
    endif

    plot_lo = 3.0d
    plot_hi = 18.0d
    if n_elements(plot_min_freq) gt 0 then plot_lo = double(plot_min_freq)
    if n_elements(plot_max_freq) gt 0 then plot_hi = double(plot_max_freq)
    if finite(plot_lo) eq 0 then plot_lo = 3.0d
    if finite(plot_hi) eq 0 then plot_hi = 18.0d

    if plot_lo gt plot_hi then begin
        swap = plot_lo
        plot_lo = plot_hi
        plot_hi = swap
    endif

    candidate_idx = where(finite(freqs) and (freqs ge plot_lo) and $ 
                          (freqs le plot_hi), n_candidates)

    if n_candidates eq 0 then begin
        print, 'WARNING: no frequencies in plotting range ', plot_lo, $ 
               ' ... ', plot_hi, ' GHz. The full available range will be plotted.'
        candidate_idx = where(finite(freqs), n_candidates)
    endif
    if n_candidates eq 0 then message, 'No finite frequencies are available for plotting.'

    ; Work with increasing frequency even if the FITS grid is reversed.
    order = sort(freqs[candidate_idx])
    candidate_idx = candidate_idx[order]

    plot_step = 0.0d
    if n_elements(plot_freq_step) gt 0 then plot_step = double(plot_freq_step)
    if (finite(plot_step) ne 0) and (plot_step gt 0) then begin
        actual_lo = freqs[candidate_idx[0]]
        actual_hi = freqs[candidate_idx[n_candidates-1L]]
        target_lo = plot_lo > actual_lo
        target_hi = plot_hi < actual_hi
        n_targets = long(floor((target_hi-target_lo)/plot_step)) + 1L
        if n_targets lt 1 then n_targets = 1L
        target_freqs = target_lo + dindgen(n_targets)*plot_step

        selected_idx = lonarr(n_targets)
        n_selected = 0L
        for it = 0L, n_targets-1L do begin
            dummy = min(abs(freqs[candidate_idx]-target_freqs[it]), i_near)
            idx_near = long(candidate_idx[i_near])

            is_new = 1B
            if n_selected gt 0 then begin
                if total(selected_idx[0:n_selected-1L] eq idx_near) gt 0 then $ 
                    is_new = 0B
            endif
            if is_new then begin
                selected_idx[n_selected] = idx_near
                n_selected++
            endif
        endfor

        if n_selected eq 0 then message, 'No frequencies were selected for plotting.'
        selected_idx = selected_idx[0:n_selected-1L]
    endif else begin
        n_selected = 9L < n_candidates
        if n_selected eq 1 then begin
            selected_idx = [long(candidate_idx[0])]
        endif else begin
            local_idx = long(round(dindgen(n_selected)*double(n_candidates-1L) / $ 
                                   double(n_selected-1L)))
            selected_idx = long(candidate_idx[local_idx])
        endelse
    endelse

    plot_freqs = freqs[selected_idx]
    if keyword_set(quiet) eq 0 then $ 
        print, 'Frequencies plotted [GHz]: ', plot_freqs
    return, plot_freqs
end
