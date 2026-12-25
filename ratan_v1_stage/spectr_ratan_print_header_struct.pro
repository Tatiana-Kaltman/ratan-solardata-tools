pro spectr_ratan_print_header_struct, fnum, s

names = tag_names(s)

for i = 0, n_elements(names)-1, 1 do begin
    printf, fnum, '# PAR.' + names[i] + ' = ' + strjoin(string(s.(i)))
endfor

end
