-- script:  lua

-- SOMMAIRE
--   1. Constantes
--   2. Carte au hasard
--   3. Nouvelle partie
--   4. Quartiers et argent
--   5. Routes
--   6. Parcs
--   7. Construction et destruction
--   8. Habitants
--   9. Revenus
--  10. Affichage de la carte
--  11. Temps
--  12. Boutons
--  13. Souris
--  14. Boucle du jeu


-- ========================================
-- 1. CONSTANTES
-- ========================================

-- --- Cases de la carte ---
ERBE=32
EAU=33
MAISSON1=34
DETANTE=37

-- --- Parcs : prix et distance ---
PRIX_DETANTE=300
PORTER_DETANTE=2
VITTESSE_PARQUE=2
BOUTTON_DETANTE=199

-- --- Routes : prix et distance ---
ROUTTE=48
PRIX_ROUTTE=10
PORTER_ROUTTE=2
BOUTTON_ROUTTE=218

-- --- Taille de la carte ---
LARGEUR_CARTIER,HAUTEUR_QUARTIE=10,10
CARTIERS_LARGEURE,QUARTIER_HOTEUR=8,6
LARGEURE_CARTE=LARGEUR_CARTIER*CARTIERS_LARGEURE
HAUTEUR_CARTTE=HAUTEUR_QUARTIE*QUARTIER_HOTEUR

-- --- Vitesses et boutons ---
VITTESSES={0.5,1,2,4}
BOUTON_MOIN=82
BOUTTON_PLUS=110
HAUTEUR_BARE=9

-- --- Prix des maisons et habitants ---
PRIX_MAISSON={50,100,200}
HABITENT_MAXX={2,5,12}
TEMP_HABITENT=10
ARGENT_DEPAR=1000


-- ========================================
-- 2. CARTE AU HASARD
-- ========================================

-- --- Valeurs au hasard ---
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

-- --- Cours d'eau ---
function rivierre()
	local x=math.random(10,LARGEURE_CARTE-11)
	for y=0,HAUTEUR_CARTTE-1 do
		x=borner(x+math.random(-1,1),0,LARGEURE_CARTE-2)
		mset(x,y,EAU)
		mset(x+1,y,EAU)
	end
end


-- ========================================
-- 3. NOUVELLE PARTIE
-- ========================================

-- --- Herbe et eau ---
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

	-- --- Argent, temps et parcs au lancement ---
	argant=ARGENT_DEPAR
	conteur=0
	temp=0
	pinsseau=false
	vitese=2
	mode_detante=false
	mode_routte=false
	bonuss={}
	habitents={}
	atente={}
	totale_habitents=0
	messsage,durer="",0

	-- --- Quartiers au lancement ---
	acheter={}
	for i=0,CARTIERS_LARGEURE*QUARTIER_HOTEUR-1 do acheter[i]=false end
	nombbre_acheter=1

	-- --- Premier quartier offert ---
	local meilleureX,meileurY,recor=3,2,-1
	for qy=2,3 do
		for qx=2,5 do
			local nonbre=conte_herbe(qx,qy)
			if nonbre>recor then meilleureX,meileurY,recor=qx,qy,nonbre end
		end
	end
	acheter[meilleureX+meileurY*CARTIERS_LARGEURE]=true

	-- --- Position de la vue ---
	cameraax=borner(meilleureX*LARGEUR_CARTIER*8+40-120,0,LARGEURE_CARTE*8-240)
	cameraay=borner(meileurY*HAUTEUR_QUARTIE*8+40-68,-HAUTEUR_BARE,
		HAUTEUR_CARTTE*8-136+HAUTEUR_BARE)
end

-- --- Compter l'herbe d'un quartier ---
function conte_herbe(qx,qy)
	local nonbre=0
	for y=qy*HAUTEUR_QUARTIE,qy*HAUTEUR_QUARTIE+HAUTEUR_QUARTIE-1 do
		for x=qx*LARGEUR_CARTIER,qx*LARGEUR_CARTIER+LARGEUR_CARTIER-1 do
			if mget(x,y)==ERBE then nonbre=nonbre+1 end
		end
	end
	return nonbre
end

-- --- Garder un nombre entre deux limites ---
function borner(valeure,minni,maxxi)
	return math.max(minni,math.min(maxxi,valeure))
end


-- ========================================
-- 4. QUARTIERS ET ARGENT
-- ========================================

-- --- Ce quartier est-il au joueur ? ---
function posseder(qx,qy)
	if qx<0 or qy<0 or qx>=CARTIERS_LARGEURE or qy>=QUARTIER_HOTEUR then return false end
	return acheter[qx+qy*CARTIERS_LARGEURE]
end

-- --- Un voisin est-il au joueur ? ---
function voisint(qx,qy)
	return posseder(qx-1,qy) or posseder(qx+1,qy)
		or posseder(qx,qy-1) or posseder(qx,qy+1)
end

-- --- Prix du prochain quartier ---
function prix_cartier()
	return 300+150*(nombbre_acheter-1)
end

-- --- Message en bas du jeu ---
function dirre(texete)
	messsage,durer=texete,120
end

-- --- Payer si possible ---
function paiyer(pris)
	if argant<pris then
		dirre("Pas assez d'argent : "..pris.."$")
		return false
	end
	argant=argant-pris
	return true
end


-- ========================================
-- 5. ROUTES
-- ========================================

-- --- Y a-t-il une route assez proche ? ---
function a_une_routte(x,y)
	for d=1,PORTER_ROUTTE do
		if mget(x-d,y)==ROUTTE or mget(x+d,y)==ROUTTE
			or mget(x,y-d)==ROUTTE or mget(x,y+d)==ROUTTE then
			return true
		end
	end
	return false
end

-- --- Choisir le dessin selon les routes voisines ---
function choisire_imaje(caze,x,y)
	if caze~=ROUTTE then return caze end
	local forme=0
	if mget(x,y-1)==ROUTTE then forme=forme+1 end
	if mget(x+1,y)==ROUTTE then forme=forme+2 end
	if mget(x,y+1)==ROUTTE then forme=forme+4 end
	if mget(x-1,y)==ROUTTE then forme=forme+8 end
	return ROUTTE+forme
end


-- ========================================
-- 6. PARCS
-- ========================================

-- --- Ajouter ou retirer le bonus d'un parc ---
function marqer_bonuss(x,y,ajou)
	for cy=y-PORTER_DETANTE,y+PORTER_DETANTE do
		for cx=x-PORTER_DETANTE,x+PORTER_DETANTE do
			if cx>=0 and cx<LARGEURE_CARTE and cy>=0 and cy<HAUTEUR_CARTTE then
				local place=cx+cy*LARGEURE_CARTE
				local nonbre=(bonuss[place] or 0)+ajou
				bonuss[place]=nonbre>0 and nonbre or nil
			end
		end
	end
end

-- --- Poser un parc, jamais dans la zone d'un autre ---
function poser_detante(x,y)
	if bonuss[x+y*LARGEURE_CARTE] then
		dirre("Trop pres d'un autre parc")
		return
	end
	if not paiyer(PRIX_DETANTE) then return end
	mset(x,y,DETANTE)
	marqer_bonuss(x,y,1)
end


-- ========================================
-- 7. CONSTRUCTION ET DESTRUCTION
-- ========================================

-- --- Est-ce quelque chose de construit ? ---
function es_un_batimant(caze)
	return caze==ROUTTE or caze==DETANTE or (caze>=MAISSON1 and caze<=MAISSON1+2)
end

-- --- Clic droit : destruction ---
function detruir(x,y)
	if not posseder(x//LARGEUR_CARTIER,y//HAUTEUR_QUARTIE) then return end
	local caze=mget(x,y)
	if not es_un_batimant(caze) then return end
	mset(x,y,ERBE)
	totale_habitents=totale_habitents-(habitents[x+y*LARGEURE_CARTE] or 0)
	habitents[x+y*LARGEURE_CARTE]=nil
	atente[x+y*LARGEURE_CARTE]=nil
	if caze==DETANTE then marqer_bonuss(x,y,-1) end
	dirre(caze==ROUTTE and "Route detruite" or "Batiment detruit")
end

-- --- Clic gauche : achat, construction, niveau ---
function cliker(x,y)

	-- --- Quartier encore libre ---
	local qx,qy=x//LARGEUR_CARTIER,y//HAUTEUR_QUARTIE
	if not posseder(qx,qy) then
		if not voisint(qx,qy) then
			dirre("Achete d'abord un quartier voisin")
		elseif paiyer(prix_cartier()) then
			acheter[qx+qy*CARTIERS_LARGEURE]=true
			nombbre_acheter=nombbre_acheter+1
			dirre("Quartier achete !")
		end
		return
	end

	-- --- Terrain du joueur ---
	local caze=mget(x,y)
	if caze==EAU then
		dirre("Impossible sur l'eau")
	elseif caze==ERBE then
		if mode_routte then
			if paiyer(PRIX_ROUTTE) then mset(x,y,ROUTTE) end
		elseif not a_une_routte(x,y) then
			dirre("Il faut une route a 2 cases")
		elseif mode_detante then
			poser_detante(x,y)
		elseif paiyer(PRIX_MAISSON[1]) then
			mset(x,y,MAISSON1)
			nouvele_maisson(x,y)
		end
	elseif caze==ROUTTE then
		dirre("Route")
	elseif caze==DETANTE then
		dirre("Parc : loyer et habitants x2 autour")
	elseif caze<MAISSON1+2 then
		if paiyer(PRIX_MAISSON[caze-MAISSON1+2]) then mset(x,y,caze+1) end
	else
		dirre("Niveau maximum")
	end
end


-- ========================================
-- 8. HABITANTS
-- ========================================

-- --- Un premier habitant dans la maison neuve ---
function nouvele_maisson(x,y)
	local place=x+y*LARGEURE_CARTE
	habitents[place]=1
	atente[place]=0
	totale_habitents=totale_habitents+1
end

-- --- Nombre de places selon le niveau de la maison ---
function place_maxxi(place)
	local caze=mget(place%LARGEURE_CARTE,place//LARGEURE_CARTE)
	return HABITENT_MAXX[caze-MAISSON1+1]
end

-- --- Arrivee de nouveaux habitants, plus rapide pres d'un parc ---
function fair_grandire()
	for place,nonbre in pairs(habitents) do
		if nonbre<place_maxxi(place) then
			atente[place]=atente[place]+(bonuss[place] and VITTESSE_PARQUE or 1)
			if atente[place]>=TEMP_HABITENT then
				habitents[place]=nonbre+1
				totale_habitents=totale_habitents+1
				atente[place]=0
			end
		end
	end
end


-- ========================================
-- 9. REVENUS
-- ========================================

-- --- Total des loyers par seconde ---
function revenu()
	local totale=0
	for place,nonbre in pairs(habitents) do
		if bonuss[place] then nonbre=nonbre*2 end
		totale=totale+nonbre
	end
	return totale
end


-- ========================================
-- 10. AFFICHAGE DE LA CARTE
-- ========================================

-- --- Couleurs sombres hors des quartiers du joueur ---
SONBRE={[5]=6,[6]=7,[7]=15,[9]=8,[10]=9}

function couleur_s(assombrire)
	for i=0,15 do
		poke4(0x3FF0*2+i,assombrire and SONBRE[i] or i)
	end
end

-- --- Grande carte ---
function desine_carte()
	for qy=0,QUARTIER_HOTEUR-1 do
		for qx=0,CARTIERS_LARGEURE-1 do
			local ecrantX=qx*LARGEUR_CARTIER*8-cameraax
			local ecrantY=qy*HAUTEUR_QUARTIE*8-cameraay
			if ecrantX<240 and ecrantY<136
				and ecrantX>-LARGEUR_CARTIER*8 and ecrantY>-HAUTEUR_QUARTIE*8 then
				couleur_s(not posseder(qx,qy))
				map(qx*LARGEUR_CARTIER,qy*HAUTEUR_QUARTIE,
					LARGEUR_CARTIER,HAUTEUR_QUARTIE,ecrantX,ecrantY,
					-1,1,choisire_imaje)
				couleur_s(false)
				rectb(ecrantX,ecrantY,LARGEUR_CARTIER*8+1,HAUTEUR_QUARTIE*8+1,
					posseder(qx,qy) and 4 or 15)
			end
		end
	end
end

-- --- Mini carte (touche Espace) ---
function mini_cartte()
	local deparX,depardY=40,20
	rect(deparX-3,depardY-3,LARGEURE_CARTE*2+6,HAUTEUR_CARTTE*2+6,0)
	for y=0,HAUTEUR_CARTTE-1 do
		for x=0,LARGEURE_CARTE-1 do
			local caze=mget(x,y)
			local couleure=caze==EAU and 9 or caze==ERBE and 6
				or caze==DETANTE and 11 or caze==ROUTTE and 14 or 2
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


-- ========================================
-- 11. TEMPS
-- ========================================

-- --- Compteur et argent chaque seconde ---
function avancer_tant()
	conteur=conteur+VITTESSES[vitese]
	if conteur>=60 then
		conteur=conteur-60
		temp=temp+1
		argant=argant+revenu()
		fair_grandire()
	end
end


-- ========================================
-- 12. BOUTONS
-- ========================================

-- --- La souris est-elle sur un bouton ? ---
function sur_boutton(sx,sy,bx)
	return sx>=bx and sx<bx+9 and sy>=0 and sy<HAUTEUR_BARE
end

function sur_detante(sx,sy)
	return sx>=BOUTTON_DETANTE and sx<BOUTTON_ROUTTE-1 and sy>=0 and sy<HAUTEUR_BARE
end

-- --- Bouton ROUTE ---
function sur_routte(sx,sy)
	return sx>=BOUTTON_ROUTTE and sx<240 and sy>=0 and sy<HAUTEUR_BARE
end

function dessinne_routte(sx,sy)
	local fon=mode_routte and 4 or sur_routte(sx,sy) and 14 or 15
	rect(BOUTTON_ROUTTE,0,240-BOUTTON_ROUTTE,HAUTEUR_BARE,fon)
	print("ROUTE",BOUTTON_ROUTTE+2,2,mode_routte and 0 or 12,false,1,true)
end

-- --- Bouton PARC ---
function dessinne_detante(sx,sy)
	local fon=mode_detante and 4 or sur_detante(sx,sy) and 14 or 15
	rect(BOUTTON_DETANTE,0,BOUTTON_ROUTTE-1-BOUTTON_DETANTE,HAUTEUR_BARE,fon)
	print("PARC",BOUTTON_DETANTE+2,2,mode_detante and 0 or 12,false,1,true)
end

-- --- Cadre de la zone d'un parc ---
function dessinne_porter(x,y)
	local cotee=(PORTER_DETANTE*2+1)*8
	rectb((x-PORTER_DETANTE)*8-cameraax,(y-PORTER_DETANTE)*8-cameraay,
		cotee,cotee,11)
end

-- --- Clic sur un bouton ---
function cliker_bouton(sx,sy)
	if sur_routte(sx,sy) then
		mode_routte=not mode_routte
		mode_detante=false
	elseif sur_detante(sx,sy) then
		mode_detante=not mode_detante
		mode_routte=false
	elseif sur_boutton(sx,sy,BOUTON_MOIN) then
		vitese=borner(vitese-1,1,#VITTESSES)
	elseif sur_boutton(sx,sy,BOUTTON_PLUS) then
		vitese=borner(vitese+1,1,#VITTESSES)
	end
end

-- --- Compteur et boutons de vitesse ---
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


-- ========================================
-- 13. SOURIS
-- ========================================

-- --- Quoi dessiner avec le clic maintenu ---
function choisire_pinceaux(x,y)
	if not posseder(x//LARGEUR_CARTIER,y//HAUTEUR_QUARTIE) then return false end
	local caze=mget(x,y)
	if caze==ERBE and mode_detante then return false end
	if mode_routte and caze~=ERBE then return false end
	if caze==ERBE or caze==MAISSON1 or caze==MAISSON1+1 then return caze end
	return false
end

-- --- Relier deux points sans trou ---
function trasser(x0,y0,x1,y1)
	local longeur=math.max(math.abs(x1-x0),math.abs(y1-y0))
	local avantX,avantY=x0,y0
	for i=1,longeur do
		local x=math.floor(x0+(x1-x0)*i/longeur+0.5)
		local y=math.floor(y0+(y1-y0)*i/longeur+0.5)
		if mode_routte and x~=avantX and y~=avantY
			and choisire_pinceaux(x,avantY)==pinsseau then
			cliker(x,avantY)
		end
		avantX,avantY=x,y
		if choisire_pinceaux(x,y)==pinsseau then
			cliker(x,y)
		end
	end
end

-- --- Suivre le clic gauche ---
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


-- ========================================
-- 14. BOUCLE DU JEU
-- ========================================

-- --- Lancement du jeu ---
nouvele_carte()
clic_avent=false
clik_droi_avant=false
musique_lancer=false

-- --- Fonction principale : 60 fois par seconde ---
function TIC()

	-- --- Musique ---
	if not musique_lancer then
		music(0,-1,-1,true)
		musique_lancer=true
	end

	-- --- Mouvement de la vue au clavier ---
	if btn(0) then cameraay=cameraay-2 end
	if btn(1) then cameraay=cameraay+2 end
	if btn(2) then cameraax=cameraax-2 end
	if btn(3) then cameraax=cameraax+2 end
	cameraax=borner(cameraax,0,LARGEURE_CARTE*8-240)
	cameraay=borner(cameraay,-HAUTEUR_BARE,HAUTEUR_CARTTE*8-136+HAUTEUR_BARE)

	-- --- Touche R : nouvelle carte ---
	if keyp(18) then nouvele_carte() end

	-- --- Temps qui passe ---
	avancer_tant()

	-- --- Position de la souris ---
	local souriX,sourrisY,clik,_,clik_droi=mouse()
	local x,y=(souriX+cameraax)//8,(sourrisY+cameraay)//8
	local sur_cartte=souriX>=0 and souriX<240
		and sourrisY>=HAUTEUR_BARE and sourrisY<136-HAUTEUR_BARE
		and x>=0 and x<LARGEURE_CARTE and y>=0 and y<HAUTEUR_CARTTE

	-- --- Clic gauche ---
	gerer_click(clik,x,y,sur_cartte)

	-- --- Clic droit ---
	if clik_droi and not clik_droi_avant and sur_cartte and not key(48) then
		pinsseau=false
		detruir(x,y)
	end
	clik_droi_avant=clik_droi

	-- --- Clic sur la barre du haut ---
	if clik and not clic_avent then
		cliker_bouton(souriX,sourrisY)
	end
	clic_avent=clik

	-- --- Dessin de la carte ---
	cls(0)
	desine_carte()

	-- --- Cadre et aide sous la souris ---
	local aid=""
	local info=""
	if sur_cartte then
		local qx,qy=x//LARGEUR_CARTIER,y//HAUTEUR_QUARTIE
		if posseder(qx,qy) then
			rectb(x*8-cameraax,y*8-cameraay,8,8,12)
			local caze=mget(x,y)
			if caze==DETANTE or (caze==ERBE and mode_detante) then
				dessinne_porter(x,y)
			end
			local nonbre=habitents[x+y*LARGEURE_CARTE]
			if nonbre then
				info="Maison : "..nonbre.."/"..place_maxxi(x+y*LARGEURE_CARTE).." habitants"
			end
			if caze==ROUTTE then aid="Route"
			elseif caze==DETANTE then aid="Loyer x2 autour"
			elseif caze==ERBE and mode_routte then aid="Route : "..PRIX_ROUTTE.."$"
			elseif caze==ERBE and not a_une_routte(x,y) then aid="Il faut une route"
			elseif caze==ERBE and mode_detante and bonuss[x+y*LARGEURE_CARTE] then
				aid="Parc trop pres"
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

	-- --- Mini carte ---
	if key(48) then mini_cartte() end

	-- --- Barre du haut ---
	rect(0,0,240,HAUTEUR_BARE,0)
	print(argant.."$",2,2,4)
	desinne_temps(souriX,sourrisY)
	dessinne_detante(souriX,sourrisY)
	dessinne_routte(souriX,sourrisY)
	print(aid,123,2,12,false,1,true)

	-- --- Message en bas ---
	rect(0,127,240,HAUTEUR_BARE,0)
	if durer>0 then
		durer=durer-1
		info=messsage
	end
	print(info,2,129,12,false,1,true)
	local texete="Habitants : "..totale_habitents
	local longeur=print(texete,0,-8,0,false,1,true)
	print(texete,238-longeur,129,4,false,1,true)
end
