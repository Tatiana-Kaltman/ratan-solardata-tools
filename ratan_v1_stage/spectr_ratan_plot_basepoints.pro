pro spectr_RATAN_plot_basepoints, prefix, mode, xr, rat, raz, ipox, frp, ifr3, a, b, xg, yg, ig, xra, gra1, gra2, wincnt

black=0&red=200&blue=100&green=40&darkgreen=8&pink=130
device, get_scr = scr,decomposed=0

!p.multi =[0, 1,1]
window, wincnt, xs = 960, ys = 650
wincnt++

fpr_str = strmid(string(frp),6,5)

plot,xr,raz,xra=xra, xsty=1, LINESTYLE=0, COLOR =0,THICK=2.5,title=fpr_str+' GHz', xtitle='Scan coordinate, arcsec', ytitle='Flux density, Jy/arcsec',charsize=1.5
oplot,xr,rat(*,0,ifr3),COLOR=green,THICK=2.5
oplot,xr,rat(*,1,ifr3),COLOR=blue,THICK=2.5

xlin=[xr(gra1),xr(gra2)]
ylin=[raz(gra1),raz(gra2)]
oplot,xlin,ylin, psym=7, COLOR =red,THICK=3.
;zer=fltarr(n1)
;oplot,xr,zer, LINESTYLE=1,COLOR =0,THICK=1.5

oplot,xr, xr*a+b, COLOR =red
 
oplot,xg,yg,LINESTYLE=0, COLOR =pink,THICK=2.5

ix = ipox - gra1
for i=0,n_elements(ix)-1,1 DO BEGIN
;fix    Attempt to subscript XG with <LONG     (         137)> is out of range.
    print, ix[i], xg(ix[i]),ix[i]+gra1
    xlin=[xg(ix[i]),xg(ix[i])]
    ylin=[yg(ix[i])+1.e3,yg(0)]
    oplot,xlin,ylin,  linestyle=2, THICK=1.
endfor

xlin=[xg(ig),xg(ig)]
ylin=[yg(ig),yg(0)]
oplot,xlin,ylin,  COLOR =darkgreen,THICK=3.

item_dat = ['scan I','AR boundaries','quiet Sun', 'scan R', 'scan L','AR residual', 'basepoints', 'central basepoint']
color_dat = [black,red,red,green, blue,pink, black,darkgreen]
spu_legend, item_dat, box=0, number=2, $
  linestyle=[0,0,0,0,0,0,2,0], psym=[0,7,0,0,0,0,0,0], thick=[2.5,2.5,2.5,2.5,2.5,2.5,1.5,3], $
  charsize=1.3, spacing=1.3, pspacing=1, $
  colors=color_dat, /left, /bottom
  
  

WRITE_PNG,'AR_'+prefix+'_basepoints_'+fpr_str+'_GHz'+'_'+mode+'.png' , TVRD(/TRUE)

end