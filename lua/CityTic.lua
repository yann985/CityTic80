-- title:   CityTic
-- author:  yann985
-- desc:    jeu de construction de ville avec des cartiers a acheter
-- version: 0.2
-- script:  lua

-- les desins
HERBE=32
EAU=33
MAISON1=34   -- niveau 2 = 35, niveau 3 = 36

-- taille d'un quartier (en cases) et nombre de quartier
LARGEUR_QUARTIER,HAUTEUR_QUARTIER=10,10
QUARTIERS_LARGEUR,QUARTIERS_HAUTEUR=8,6
LARGEUR_CARTE=LARGEUR_QUARTIER*QUARTIERS_LARGEUR   -- 80 cases
HAUTEUR_CARTE=HAUTEUR_QUARTIER*QUARTIERS_HAUTEUR   -- 60 cases
VITESSES={0.5,1,2,4}      -- les vitesse du temps
BOUTON_MOINS=82           -- position x des bouton
BOUTON_PLUS=110
HAUTEUR_BARRE=9          -- la bare du haut

PRIX_MAISON={50,100,200}  -- construir, niveau 2, niveau 3
GAIN={2,5,12}             -- argent par segonde
ARGENT_DEPART=1000        -- la some au debut de la partie

------------------------------------------------ carte au hasard

-- bruit : des valeur au hasard, lissees entre elles
function bruit(pas)
	local grille={}
	for j=0,HAUTEUR_CARTE//pas+1 do
		grille[j]={}
		for i=0,LARGEUR_CARTE//pas+1 do grille[j][i]=math.random() end
	end
	return function(x,y)
		local i,j=x//pas,y//pas
		local partX,partY=(x%pas)/pas,(y%pas)/pas
		local haut=grille[j][i]+(grille[j][i+1]-grille[j][i])*partX
		local bas=grille[j+1][i]+(grille[j+1][i+1]-grille[j+1][i])*partX
		return haut+(bas-haut)*partY
	end
end

function riviere()
	local x=math.random(10,LARGEUR_CARTE-11)
	for y=0,HAUTEUR_CARTE-1 do
		x=borne(x+math.random(-1,1),0,LARGEUR_CARTE-2)
		mset(x,y,EAU)
		mset(x+1,y,EAU)
	end
end

function nouvelle_carte()
	math.randomseed(tstamp()+math.floor(time()))
	local grand,petit=bruit(12),bruit(5)
	for y=0,HAUTEUR_CARTE-1 do
		for x=0,LARGEUR_CARTE-1 do
			local valeur=grand(x,y)*0.7+petit(x,y)*0.3
			mset(x,y,valeur<0.38 and EAU or HERBE)
		end
	end
	riviere()

	argent=ARGENT_DEPART
	compteur=0
	temps=0                  -- secondes de jeu
	pinceau=false
	vitesse=2                -- 2 veut dire x1
	message,duree="",0

	achete={}
	for i=0,QUARTIERS_LARGEUR*QUARTIERS_HAUTEUR-1 do achete[i]=false end
	nombre_achetes=1

	-- depart : le quartier du centre qui a le plus d'erbe
	local meilleurX,meilleurY,record=3,2,-1
	for qy=2,3 do
		for qx=2,5 do
			local nombre=compte_herbe(qx,qy)
			if nombre>record then meilleurX,meilleurY,record=qx,qy,nombre end
		end
	end
	achete[meilleurX+meilleurY*QUARTIERS_LARGEUR]=true

	cameraX=borne(meilleurX*LARGEUR_QUARTIER*8+40-120,0,LARGEUR_CARTE*8-240)
	cameraY=borne(meilleurY*HAUTEUR_QUARTIER*8+40-68,-HAUTEUR_BARRE,HAUTEUR_CARTE*8-136)
end

function compte_herbe(qx,qy)
	local nombre=0
	for y=qy*HAUTEUR_QUARTIER,qy*HAUTEUR_QUARTIER+HAUTEUR_QUARTIER-1 do
		for x=qx*LARGEUR_QUARTIER,qx*LARGEUR_QUARTIER+LARGEUR_QUARTIER-1 do
			if mget(x,y)==HERBE then nombre=nombre+1 end
		end
	end
	return nombre
end

------------------------------------------------ les regles

function borne(valeur,mini,maxi)
	return math.max(mini,math.min(maxi,valeur))
end

function possede(qx,qy)
	if qx<0 or qy<0 or qx>=QUARTIERS_LARGEUR or qy>=QUARTIERS_HAUTEUR then return false end
	return achete[qx+qy*QUARTIERS_LARGEUR]
end

-- on achete seulment a coter d'un quartier qu'on a deja
function voisin(qx,qy)
	return possede(qx-1,qy) or possede(qx+1,qy)
		or possede(qx,qy-1) or possede(qx,qy+1)
end

function prix_quartier()
	return 300+150*(nombre_achetes-1)
end

function dire(texte)
	message,duree=texte,120
end

function payer(prix)
	if argent<prix then
		dire("Pas asser d'argent : "..prix.."$")
		return false
	end
	argent=argent-prix
	return true
end

function cliquer(x,y)
	local qx,qy=x//LARGEUR_QUARTIER,y//HAUTEUR_QUARTIER
	if not possede(qx,qy) then
		if not voisin(qx,qy) then
			dire("Achete d'abord un quartier voisin")
		elseif payer(prix_quartier()) then
			achete[qx+qy*QUARTIERS_LARGEUR]=true
			nombre_achetes=nombre_achetes+1
			dire("Quartier acheter !")
		end
		return
	end
	local case=mget(x,y)
	if case==EAU then
		dire("Imposible sur l'eau")
	elseif case==HERBE then
		if payer(PRIX_MAISON[1]) then mset(x,y,MAISON1) end
	elseif case<MAISON1+2 then
		if payer(PRIX_MAISON[case-MAISON1+2]) then mset(x,y,case+1) end
	else
		dire("Niveau maximum")
	end
end

function revenus()
	local total=0   -- sans batiment on gagne rien
	for y=0,HAUTEUR_CARTE-1 do
		for x=0,LARGEUR_CARTE-1 do
			local niveau=mget(x,y)-MAISON1+1
			if niveau>=1 and niveau<=3 then total=total+GAIN[niveau] end
		end
	end
	return total
end

------------------------------------------------ l'afichage

-- couleurs plus sombre pour les quartiers pas achetes
SOMBRE={[5]=6,[6]=7,[7]=15,[9]=8,[10]=9}

function couleurs(assombrir)
	for i=0,15 do
		poke4(0x3FF0*2+i,assombrir and SOMBRE[i] or i)
	end
end

function dessine_carte()
	for qy=0,QUARTIERS_HAUTEUR-1 do
		for qx=0,QUARTIERS_LARGEUR-1 do
			local ecranX=qx*LARGEUR_QUARTIER*8-cameraX
			local ecranY=qy*HAUTEUR_QUARTIER*8-cameraY
			if ecranX<240 and ecranY<136
				and ecranX>-LARGEUR_QUARTIER*8 and ecranY>-HAUTEUR_QUARTIER*8 then
				couleurs(not possede(qx,qy))
				map(qx*LARGEUR_QUARTIER,qy*HAUTEUR_QUARTIER,
					LARGEUR_QUARTIER,HAUTEUR_QUARTIER,ecranX,ecranY)
				couleurs(false)
				rectb(ecranX,ecranY,LARGEUR_QUARTIER*8+1,HAUTEUR_QUARTIER*8+1,
					possede(qx,qy) and 4 or 15)
			end
		end
	end
end

-- voir toute la ville (touche Espace)
function mini_carte()
	local departX,departY=40,20
	rect(departX-3,departY-3,LARGEUR_CARTE*2+6,HAUTEUR_CARTE*2+6,0)
	for y=0,HAUTEUR_CARTE-1 do
		for x=0,LARGEUR_CARTE-1 do
			local case=mget(x,y)
			local couleur=case==EAU and 9 or case==HERBE and 6 or 2
			rect(departX+x*2,departY+y*2,2,2,couleur)
		end
	end
	for qy=0,QUARTIERS_HAUTEUR-1 do
		for qx=0,QUARTIERS_LARGEUR-1 do
			if possede(qx,qy) then
				rectb(departX+qx*LARGEUR_QUARTIER*2,departY+qy*HAUTEUR_QUARTIER*2,
					LARGEUR_QUARTIER*2,HAUTEUR_QUARTIER*2,4)
			end
		end
	end
end

------------------------------------------------ le temps

-- une seconde de jeu = 60 images a la vitesse x1
function avancer_temps()
	compteur=compteur+VITESSES[vitesse]
	if compteur>=60 then
		compteur=compteur-60
		temps=temps+1
		argent=argent+revenus()
	end
end

function sur_bouton(sx,sy,bx)
	return sx>=bx and sx<bx+9 and sy>=0 and sy<HAUTEUR_BARRE
end

function cliquer_boutons(sx,sy)
	if sur_bouton(sx,sy,BOUTON_MOINS) then
		vitesse=borne(vitesse-1,1,#VITESSES)
	elseif sur_bouton(sx,sy,BOUTON_PLUS) then
		vitesse=borne(vitesse+1,1,#VITESSES)
	end
end

function dessine_bouton(bx,signe,souris_dessus)
	rect(bx,0,9,HAUTEUR_BARRE,souris_dessus and 14 or 15)
	print(signe,bx+2,2,12)
end

function dessine_temps(sx,sy)
	print(string.format("%02d:%02d",temps//60,temps%60),48,2,12)
	dessine_bouton(BOUTON_MOINS,"-",sur_bouton(sx,sy,BOUTON_MOINS))
	print("x"..VITESSES[vitesse],BOUTON_MOINS+12,2,4,false,1,true)
	dessine_bouton(BOUTON_PLUS,"+",sur_bouton(sx,sy,BOUTON_PLUS))
end

------------------------------------------------ dessiner les maison

-- ce qu'on peut dessiner a partir de cette case : l'herbe ou une
-- maison de niveau 1 ou 2. sinon la reponse est false
function choisir_pinceau(x,y)
	if not possede(x//LARGEUR_QUARTIER,y//HAUTEUR_QUARTIER) then return false end
	local case=mget(x,y)
	if case==HERBE or case==MAISON1 or case==MAISON1+1 then return case end
	return false
end

-- construit ou ameliore toute les cases entre deux position de la souris,
-- comme ca il n'y a pas de trous si la souris va vite
function tracer(x0,y0,x1,y1)
	local longueur=math.max(math.abs(x1-x0),math.abs(y1-y0))
	for i=1,longueur do
		local x=math.floor(x0+(x1-x0)*i/longueur+0.5)
		local y=math.floor(y0+(y1-y0)*i/longueur+0.5)
		-- seulment les case pareil que la premiere
		if choisir_pinceau(x,y)==pinceau then
			cliquer(x,y)
		end
	end
end

-- la premiere case choisi ce qu'on dessine : des nouvelle maison,
-- ou le niveau au dessus. pas d'achat de quartier par erreur
function gerer_clic(clic,x,y,sur_carte)
	if not clic or key(48) then
		pinceau=false
	elseif not clic_avant then
		if sur_carte then
			pinceau=choisir_pinceau(x,y)
			dernierX,dernierY=x,y
			cliquer(x,y)
		end
	elseif pinceau then
		if not sur_carte then
			dernierX=nil
		else
			if dernierX then
				tracer(dernierX,dernierY,x,y)
			else
				tracer(x,y-1,x,y)
			end
			dernierX,dernierY=x,y
		end
	end
end

------------------------------------------------ boucle du jeu

nouvelle_carte()
clic_avant=false
musique_lancee=false

function TIC()
	-- la musique (piste 0) tourne en boucle
	if not musique_lancee then
		music(0,-1,-1,true)
		musique_lancee=true
	end

	-- fleches : bouger la camera
	if btn(0) then cameraY=cameraY-2 end
	if btn(1) then cameraY=cameraY+2 end
	if btn(2) then cameraX=cameraX-2 end
	if btn(3) then cameraX=cameraX+2 end
	cameraX=borne(cameraX,0,LARGEUR_CARTE*8-240)
	cameraY=borne(cameraY,-HAUTEUR_BARRE,HAUTEUR_CARTE*8-136)

	if keyp(18) then nouvelle_carte() end  -- touche R

	avancer_temps()

	local sourisX,sourisY,clic=mouse()
	local x,y=(sourisX+cameraX)//8,(sourisY+cameraY)//8
	local sur_carte=sourisX>=0 and sourisX<240
		and sourisY>=HAUTEUR_BARRE and sourisY<136
		and x>=0 and x<LARGEUR_CARTE and y>=0 and y<HAUTEUR_CARTE
	gerer_clic(clic,x,y,sur_carte)
	if clic and not clic_avant then
		cliquer_boutons(sourisX,sourisY)
	end
	clic_avant=clic

	cls(0)
	dessine_carte()

	local aide=""
	if sur_carte then
		local qx,qy=x//LARGEUR_QUARTIER,y//HAUTEUR_QUARTIER
		if possede(qx,qy) then
			rectb(x*8-cameraX,y*8-cameraY,8,8,12)
			local case=mget(x,y)
			if case==HERBE then aide="Construir : "..PRIX_MAISON[1].."$"
			elseif case==MAISON1 or case==MAISON1+1 then
				aide="Ameliorer : "..PRIX_MAISON[case-MAISON1+2].."$"
			end
		else
			rectb(qx*LARGEUR_QUARTIER*8-cameraX,qy*HAUTEUR_QUARTIER*8-cameraY,
				LARGEUR_QUARTIER*8+1,HAUTEUR_QUARTIER*8+1,voisin(qx,qy) and 12 or 2)
			aide="Quartier : "..prix_quartier().."$"
		end
	end

	if key(48) then mini_carte() end  -- Espace

	rect(0,0,240,HAUTEUR_BARRE,0)
	print(argent.."$",2,2,4)
	dessine_temps(sourisX,sourisY)
	print(aide,126,2,12,false,1,true)
	if duree>0 then
		duree=duree-1
		rect(0,127,240,9,0)
		print(message,2,129,12,false,1,true)
	end
end
