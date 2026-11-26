-- script:  lua

ERBE=32
EAU=33
MAISSON1=34
DETANTE=37
PRIX_DETANTE=300
PORTER_DETANTE=8
BOUTTON_DETANTE=212

LARGEUR_CARTIER,HAUTEUR_QUARTIE=10,10
CARTIERS_LARGEURE,QUARTIER_HOTEUR=8,6
LARGEURE_CARTE=LARGEUR_CARTIER*CARTIERS_LARGEURE
HAUTEUR_CARTTE=HAUTEUR_QUARTIE*QUARTIER_HOTEUR
VITTESSES={0.5,1,2,4}
BOUTON_MOIN=82
BOUTTON_PLUS=110
HAUTEUR_BARE=9

PRIX_MAISSON={50,100,200}
GAINT={2,5,12}
ARGENT_DEPAR=1000

function bruie(pas)
	local grile={}
	for j=0,HAUTEUR_CARTTE//pas+1 do
		grile[j]={}
		for i=0,LARGEURE_CARTE//pas+1 do grile[j][i]=math.random() end
	end
	return function(x,y)
		local i,j=x//pas,y//pas
		local partieX,partiY=(x%pas)/pas,(y%pas)/pas
		local hau=grile[j][i]+(grile[j][i+1]-grile[j][i])*partieX
		local baa=grile[j+1][i]+(grile[j+1][i+1]-grile[j+1][i])*partieX
		return hau+(baa-hau)*partiY
	end
end

function rivierre()
	local x=math.random(10,LARGEURE_CARTE-11)
	for y=0,HAUTEUR_CARTTE-1 do
		x=borner(x+math.random(-1,1),0,LARGEURE_CARTE-2)
		mset(x,y,EAU)
		mset(x+1,y,EAU)
	end
end

function nouvele_carte()
	math.randomseed(tstamp()+math.floor(time()))
	local grant,peti=bruie(12),bruie(5)
	for y=0,HAUTEUR_CARTTE-1 do
		for x=0,LARGEURE_CARTE-1 do
			local valeure=grant(x,y)*0.7+peti(x,y)*0.3
			mset(x,y,valeure<0.38 and EAU or ERBE)
		end
	end
	rivierre()

	argant=ARGENT_DEPAR
	conteur=0
	temp=0
	pinsseau=false
	vitese=2
	mode_detante=false
	bonuss={}
	messsage,durer="",0

	acheter={}
	for i=0,CARTIERS_LARGEURE*QUARTIER_HOTEUR-1 do acheter[i]=false end
	nombre_acheter=1

	local meilleureX,meileurY,recor=3,2,-1
	for qy=2,3 do
		for qx=2,5 do
			local nonbre=conte_herbe(qx,qy)
			if nonbre>recor then meilleureX,meileurY,recor=qx,qy,nonbre end
		end
	end
	acheter[meilleureX+meileurY*CARTIERS_LARGEURE]=true

	cameraax=borner(meilleureX*LARGEUR_CARTIER*8+40-120,0,LARGEURE_CARTE*8-240)
	cameraay=borner(meileurY*HAUTEUR_QUARTIE*8+40-68,-HAUTEUR_BARE,HAUTEUR_CARTTE*8-136)
end

function conte_herbe(qx,qy)
	local nonbre=0
	for y=qy*HAUTEUR_QUARTIE,qy*HAUTEUR_QUARTIE+HAUTEUR_QUARTIE-1 do
		for x=qx*LARGEUR_CARTIER,qx*LARGEUR_CARTIER+LARGEUR_CARTIER-1 do
			if mget(x,y)==ERBE then nonbre=nonbre+1 end
		end
	end
	return nonbre
end

function borner(valeure,mini,maxi)
	return math.max(mini,math.min(maxi,valeure))
end

function posseder(qx,qy)
	if qx<0 or qy<0 or qx>=CARTIERS_LARGEURE or qy>=QUARTIER_HOTEUR then return false end
	return acheter[qx+qy*CARTIERS_LARGEURE]
end

function voisint(qx,qy)
	return posseder(qx-1,qy) or posseder(qx+1,qy)
		or posseder(qx,qy-1) or posseder(qx,qy+1)
end

function prix_cartier()
	return 300+150*(nombre_acheter-1)
end

function dirre(texete)
	messsage,durer=texete,120
end

function paiyer(pris)
	if argant<pris then
		dirre("Pas assez d'argent : "..pris.."$")
		return false
	end
	argant=argant-pris
	return true
end

function poser_detante(x,y)
	if not paiyer(PRIX_DETANTE) then return end
	mset(x,y,DETANTE)
	for cy=y-PORTER_DETANTE,y+PORTER_DETANTE do
		for cx=x-PORTER_DETANTE,x+PORTER_DETANTE do
			if cx>=0 and cx<LARGEURE_CARTE and cy>=0 and cy<HAUTEUR_CARTTE then
				bonuss[cx+cy*LARGEURE_CARTE]=true
			end
		end
	end
end

function cliker(x,y)
	local qx,qy=x//LARGEUR_CARTIER,y//HAUTEUR_QUARTIE
	if not posseder(qx,qy) then
		if not voisint(qx,qy) then
			dirre("Achete d'abord un quartier voisin")
		elseif paiyer(prix_cartier()) then
			acheter[qx+qy*CARTIERS_LARGEURE]=true
			nombre_acheter=nombre_acheter+1
			dirre("Quartier achete !")
		end
		return
	end
	local caze=mget(x,y)
	if caze==EAU then
		dirre("Impossible sur l'eau")
	elseif caze==ERBE then
		if mode_detante then
			poser_detante(x,y)
		elseif paiyer(PRIX_MAISSON[1]) then
			mset(x,y,MAISSON1)
		end
	elseif caze==DETANTE then
		dirre("Lieu de detente : loyer x2 autour")
	elseif caze<MAISSON1+2 then
		if paiyer(PRIX_MAISSON[caze-MAISSON1+2]) then mset(x,y,caze+1) end
	else
		dirre("Niveau maximum")
	end
end

function revenu()
	local totale=0
	for y=0,HAUTEUR_CARTTE-1 do
		for x=0,LARGEURE_CARTE-1 do
			local nivau=mget(x,y)-MAISSON1+1
			if nivau>=1 and nivau<=3 then
				local loyer=GAINT[nivau]
				if bonuss[x+y*LARGEURE_CARTE] then loyer=loyer*2 end
				totale=totale+loyer
			end
		end
	end
	return totale
end

SONBRE={[5]=6,[6]=7,[7]=15,[9]=8,[10]=9}

function couleur_s(assombrire)
	for i=0,15 do
		poke4(0x3FF0*2+i,assombrire and SONBRE[i] or i)
	end
end

function desine_carte()
	for qy=0,QUARTIER_HOTEUR-1 do
		for qx=0,CARTIERS_LARGEURE-1 do
			local ecrantX=qx*LARGEUR_CARTIER*8-cameraax
			local ecrantY=qy*HAUTEUR_QUARTIE*8-cameraay
			if ecrantX<240 and ecrantY<136
				and ecrantX>-LARGEUR_CARTIER*8 and ecrantY>-HAUTEUR_QUARTIE*8 then
				couleur_s(not posseder(qx,qy))
				map(qx*LARGEUR_CARTIER,qy*HAUTEUR_QUARTIE,
					LARGEUR_CARTIER,HAUTEUR_QUARTIE,ecrantX,ecrantY)
				couleur_s(false)
				rectb(ecrantX,ecrantY,LARGEUR_CARTIER*8+1,HAUTEUR_QUARTIE*8+1,
					posseder(qx,qy) and 4 or 15)
			end
		end
	end
end

function mini_cartte()
	local deparX,depardY=40,20
	rect(deparX-3,depardY-3,LARGEURE_CARTE*2+6,HAUTEUR_CARTTE*2+6,0)
	for y=0,HAUTEUR_CARTTE-1 do
		for x=0,LARGEURE_CARTE-1 do
			local caze=mget(x,y)
			local couleure=caze==EAU and 9 or caze==ERBE and 6
				or caze==DETANTE and 11 or 2
			rect(deparX+x*2,depardY+y*2,2,2,couleure)
		end
	end
	for qy=0,QUARTIER_HOTEUR-1 do
		for qx=0,CARTIERS_LARGEURE-1 do
			if posseder(qx,qy) then
				rectb(deparX+qx*LARGEUR_CARTIER*2,depardY+qy*HAUTEUR_QUARTIE*2,
					LARGEUR_CARTIER*2,HAUTEUR_QUARTIE*2,4)
			end
		end
	end
end

function avancer_tant()
	conteur=conteur+VITTESSES[vitese]
	if conteur>=60 then
		conteur=conteur-60
		temp=temp+1
		argant=argant+revenu()
	end
end

function sur_boutton(sx,sy,bx)
	return sx>=bx and sx<bx+9 and sy>=0 and sy<HAUTEUR_BARE
end

function sur_detante(sx,sy)
	return sx>=BOUTTON_DETANTE and sx<240 and sy>=0 and sy<HAUTEUR_BARE
end

function dessine_detante(sx,sy)
	local fond=mode_detante and 4 or sur_detante(sx,sy) and 14 or 15
	rect(BOUTTON_DETANTE,0,240-BOUTTON_DETANTE,HAUTEUR_BARE,fond)
	print("PARC",BOUTTON_DETANTE+3,2,mode_detante and 0 or 12)
end

function dessine_portee(x,y)
	local cote=(PORTER_DETANTE*2+1)*8
	rectb((x-PORTER_DETANTE)*8-cameraax,(y-PORTER_DETANTE)*8-cameraay,
		cote,cote,11)
end

function cliquer_bouton(sx,sy)
	if sur_detante(sx,sy) then
		mode_detante=not mode_detante
	elseif sur_boutton(sx,sy,BOUTON_MOIN) then
		vitese=borner(vitese-1,1,#VITTESSES)
	elseif sur_boutton(sx,sy,BOUTTON_PLUS) then
		vitese=borner(vitese+1,1,#VITTESSES)
	end
end

function dessine_boutton(bx,sinie,souri_dessu)
	rect(bx,0,9,HAUTEUR_BARE,souri_dessu and 14 or 15)
	print(sinie,bx+2,2,12)
end

function desinne_temps(sx,sy)
	print(string.format("%02d:%02d",temp//60,temp%60),48,2,12)
	dessine_boutton(BOUTON_MOIN,"-",sur_boutton(sx,sy,BOUTON_MOIN))
	print("x"..VITTESSES[vitese],BOUTON_MOIN+12,2,4,false,1,true)
	dessine_boutton(BOUTTON_PLUS,"+",sur_boutton(sx,sy,BOUTTON_PLUS))
end

function choisire_pinceaux(x,y)
	if not posseder(x//LARGEUR_CARTIER,y//HAUTEUR_QUARTIE) then return false end
	local caze=mget(x,y)
	if caze==ERBE and mode_detante then return false end
	if caze==ERBE or caze==MAISSON1 or caze==MAISSON1+1 then return caze end
	return false
end

function trasser(x0,y0,x1,y1)
	local longeur=math.max(math.abs(x1-x0),math.abs(y1-y0))
	for i=1,longeur do
		local x=math.floor(x0+(x1-x0)*i/longeur+0.5)
		local y=math.floor(y0+(y1-y0)*i/longeur+0.5)
		if choisire_pinceaux(x,y)==pinsseau then
			cliker(x,y)
		end
	end
end

function gerer_click(clik,x,y,sur_cartte)
	if not clik or key(48) then
		pinsseau=false
	elseif not clic_avent then
		if sur_cartte then
			pinsseau=choisire_pinceaux(x,y)
			dernieX,derniereY=x,y
			cliker(x,y)
		end
	elseif pinsseau then
		if not sur_cartte then
			dernieX=nil
		else
			if dernieX then
				trasser(dernieX,derniereY,x,y)
			else
				trasser(x,y-1,x,y)
			end
			dernieX,derniereY=x,y
		end
	end
end

nouvele_carte()
clic_avent=false
musique_lancer=false

function TIC()
	if not musique_lancer then
		music(0,-1,-1,true)
		musique_lancer=true
	end

	if btn(0) then cameraay=cameraay-2 end
	if btn(1) then cameraay=cameraay+2 end
	if btn(2) then cameraax=cameraax-2 end
	if btn(3) then cameraax=cameraax+2 end
	cameraax=borner(cameraax,0,LARGEURE_CARTE*8-240)
	cameraay=borner(cameraay,-HAUTEUR_BARE,HAUTEUR_CARTTE*8-136)

	if keyp(18) then nouvele_carte() end

	avancer_tant()

	local souriX,sourrisY,clik=mouse()
	local x,y=(souriX+cameraax)//8,(sourrisY+cameraay)//8
	local sur_cartte=souriX>=0 and souriX<240
		and sourrisY>=HAUTEUR_BARE and sourrisY<136
		and x>=0 and x<LARGEURE_CARTE and y>=0 and y<HAUTEUR_CARTTE
	gerer_click(clik,x,y,sur_cartte)
	if clik and not clic_avent then
		cliquer_bouton(souriX,sourrisY)
	end
	clic_avent=clik

	cls(0)
	desine_carte()

	local aid=""
	if sur_cartte then
		local qx,qy=x//LARGEUR_CARTIER,y//HAUTEUR_QUARTIE
		if posseder(qx,qy) then
			rectb(x*8-cameraax,y*8-cameraay,8,8,12)
			local caze=mget(x,y)
			if caze==DETANTE or (caze==ERBE and mode_detante) then
				dessine_portee(x,y)
			end
			if caze==DETANTE then aid="Loyer x2 autour"
			elseif caze==ERBE and mode_detante then aid="Detente : "..PRIX_DETANTE.."$"
			elseif caze==ERBE then aid="Construire : "..PRIX_MAISSON[1].."$"
			elseif caze==MAISSON1 or caze==MAISSON1+1 then
				aid="Ameliorer : "..PRIX_MAISSON[caze-MAISSON1+2].."$"
			end
		else
			rectb(qx*LARGEUR_CARTIER*8-cameraax,qy*HAUTEUR_QUARTIE*8-cameraay,
				LARGEUR_CARTIER*8+1,HAUTEUR_QUARTIE*8+1,voisint(qx,qy) and 12 or 2)
			aid="Quartier : "..prix_cartier().."$"
		end
	end

	if key(48) then mini_cartte() end

	rect(0,0,240,HAUTEUR_BARE,0)
	print(argant.."$",2,2,4)
	desinne_temps(souriX,sourrisY)
	dessine_detante(souriX,sourrisY)
	print(aid,126,2,12,false,1,true)
	if durer>0 then
		durer=durer-1
		rect(0,127,240,9,0)
		print(messsage,2,129,12,false,1,true)
	end
end
