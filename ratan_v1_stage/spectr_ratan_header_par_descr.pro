function spectr_ratan_header_par_descr, hdr, parname

return, '# ' + parname + ' = ' + string(fxpar(hdr, parname))

end
