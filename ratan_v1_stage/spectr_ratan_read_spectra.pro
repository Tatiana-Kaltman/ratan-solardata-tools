;+
; Read the v1 spectra-at-positions output file.
;-
pro spectr_ratan_read_spectra, fnum, filename, $ 
    mainstr, parstr, freqs, pos, right, left, quiet

    openr, fnum, filename

    line = ''
    fstate = 'header'
    mainstr = !NULL
    parstr = !NULL

    while ~eof(fnum) do begin
        readf, fnum, line
        case fstate of
            'header': begin
                cstate = spectr_ratan_read_headline(line, sect, key, value)
                if strcmp(sect, 'MAIN') then begin
                    mainstr = create_struct(key, value, mainstr)
                    if strcmp(key, 'N_POS') then n_pos = fix(value)
                    if strcmp(key, 'N_FREQS') then n_freqs = fix(value)
                endif
                if strcmp(sect, 'PAR') then parstr = create_struct(key, value, parstr)

                if cstate eq -1 then begin
                    pos = dblarr(n_pos)
                    freqs = dblarr(n_freqs)
                    right = dblarr(n_pos, n_freqs)
                    left  = dblarr(n_pos, n_freqs)
                    quiet = dblarr(n_pos, n_freqs)

                    out = double(strsplit(line, ' ', /extract))
                    shift = out[0]
                    mainstr = create_struct('shift', shift, mainstr)
                    for k = 0, n_pos-1 do pos[k] = out[3*k + 1]

                    fstate = 'data'
                    cnt = 0
                endif
            end
            else: begin
                out = double(strsplit(line, ' ', /extract))
                freqs[cnt] = out[0]
                for k = 0, n_pos-1 do begin
                    right[k,cnt] = out[3*k + 1]
                    left[k,cnt]  = out[3*k + 2]
                    quiet[k,cnt] = out[3*k + 3]
                endfor
                cnt++
                if cnt ge n_freqs then break
            end
        endcase
    endwhile

    close, fnum
end
