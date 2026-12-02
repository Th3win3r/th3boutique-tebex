Config = {""}

-- Catégories
Config.Categories = {
    { id = "vehicules", label = "Véhicules", icon = "fa-car" },
    { id = "weapons", label = "Armes", icon = "fa-gun" },
    { id = "caisses", label = "Caisses", icon = "fa-box" },
    { id = "packs", label = "Packs", icon = "fa-cubes" },
    { id = "vip", label = "VIP", icon = "fa-crown" },
    { id = "coins", label = "Biscuits", icon = "fa-coins", description = "Pour acheter des biscuits, faites un ticket sur notre Discord ! https://discord.gg/" },
    { id = "admin", label = "Gestion ADMIN", icon = "fa-shield-alt", adminOnly = true }
}

-- Items
Config.Items = {
    vehicules = {
        {
            name = "Quan Hawk",
            price = 350,
            spawnName = "quanhawkv2",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023207636.png",
            tags = {"4 Places"},
            description = "Un SUV d'exception taillé dans le diamant pur. Puissance brute, allure royale — pour ceux qui refusent de passer inaperçus."
        },
        {
            name = "BMW M8 CS Néon",
            price = 400,
            spawnName = "2ncsbmwm8",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023213459.png",
            tags = {"2 Places"},
            description = "La M8 CS réinventée sous des néons envoûtants. Performances de supercar, esthétique de légende — une bête qui brille autant qu'elle rugit."
        },
        {
            name = "BMW M760i",
            price = 150,
            spawnName = "17m760i",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023218200.png",
            tags = {"4 Places"},
            description = "Le luxe allemand à son apogée. Confort souverain, V12 dévastateur — la berline des grands patrons."
        },
        {
            name = "BMW XB7",
            price = 200,
            spawnName = "20xb7",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023222395.png",
            tags = {"4 Places"},
            description = "Le SUV le plus exclusif de BMW. Dimensions XXL, finitions ultra-premium — quand le confort rencontre la domination."
        },
        {
            name = "2022 G63",
            price = 400,
            spawnName = "22g63",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023226486.png",
            tags = {"4 Places"},
            description = "L'icône des rues. Le G63 2022 allie brutalité et élégance pour un résultat sans compromis. Là où il passe, les regards ne reviennent pas."
        },
        {
            name = "Ferrari 488 Spider",
            price = 150,
            spawnName = "488animated",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023230064.png",
            tags = {"2 Places"},
            description = "Toit ouvert, moteur hurlant, adrénaline garantie. La 488 Spider est une lettre d'amour à la vitesse signée Ferrari."
        },
        {
            name = "BMW M8 GC",
            price = 400,
            spawnName = "bmw8mm",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023233506.png",
            tags = {"4 Places"},
            description = "Gran Coupé de caractère. Quatre portes, zéro concession sur la performance. La M8 GC est l'arme ultime du gentleman pilote."
        },
        {
            name = "Bugatti Chiron 2019",
            price = 500,
            spawnName = "2019chiron",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023238755.png",
            tags = {"2 Places"},
            description = "1 500 chevaux. Le sommet absolu de l'ingénierie automobile. La Chiron 2019 n'est pas une voiture, c'est une œuvre d'art qui dévore l'asphalte."
        },
        {
            name = "Corvette C8",
            price = 100,
            spawnName = "c8p1",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023241910.png",
            tags = {"2 Places"},
            description = "L'américaine qui a tout changé. Moteur central, design agressif, prix imbattable — la C8 prouve que le rêve est accessible."
        },
        {
            name = "Lamborghini Huracan RGB Edition",
            price = 350,
            spawnName = "choilambo",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023246238.png",
            tags = {"2 Places"},
            description = "Une Huracán, c'est déjà un événement. En édition RGB, c'est un spectacle à elle seule. Vitesse italienne, lumières infinies."
        },
        {
            name = "Brabus G900",
            price = 450,
            spawnName = "DL_G900",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023249660.png",
            tags = {"4 Places"},
            description = "900 chevaux dans un G-Wagen. Brabus a pris une légende et l'a transformée en monstre absolu. Aucune route ne lui résiste."
        },
        {
            name = "Tesla Cybertruck",
            price = 350,
            spawnName = "DLcyber",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023253642.png",
            tags = {"4 Places"},
            description = "Venu du futur, construit pour dominer. Le Cybertruck repousse toutes les limites du possible avec son blindage en acier inoxydable et sa puissance électrique dévastatrice."
        },
        {
            name = "Brabus G900 6x6",
            price = 500,
            spawnName = "g900przemo6x6",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023258153.png",
            tags = {"4 Places"},
            description = "Six roues. 900 chevaux. Zéro rival. Le Brabus G900 6x6 est le véhicule le plus intimidant de la planète — une forteresse roulante pour les intouchables."
        },
        {
            name = "Apollo Evo",
            price = 450,
            spawnName = "eve",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023301767.png",
            tags = {"2 Places"},
            description = "Née sur circuit, lâchée dans les rues. L'Apollo Evo est une hypercar allemande à l'état pur — aérodynamisme extrême, puissance sans limite."
        },
        {
            name = "Golf 8 GTI",
            price = 100,
            spawnName = "golf8gti",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023305133.png",
            tags = {"4 Places"},
            description = "La sportive du peuple, mais version élite. La Golf 8 GTI offre un plaisir de conduite addictif dans un package aussi discret qu'explosif."
        },
        {
            name = "GT 63s AMG",
            price = 250,
            spawnName = "gt63",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023308329.png",
            tags = {"4 Places"},
            description = "Quatre portes, quatre roues motrices, 630 chevaux. Le GT 63s AMG est la définition de la berline de combat — élégance en surface, rage en dessous."
        },
        {
            name = "Ninja H2",
            price = 200,
            spawnName = "ninjah2",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023311351.png",
            tags = {"1 Places"},
            description = "La moto la plus sauvage de Kawasaki. Le compresseur de la Ninja H2 vous propulse dans une autre dimension — pour les pilotes qui n'ont pas peur du vent."
        },
        {
            name = "Tesla Model 3",
            price = 300,
            spawnName = "model3",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023314732.png",
            tags = {"4 Places"},
            description = "Silencieuse, rapide, connectée. La Model 3 redéfinit ce qu'une berline peut être — technologie de pointe et accélération foudroyante dans un design épuré."
        },
        {
            name = "BMW M3 G80 Competition",
            price = 400,
            spawnName = "m3g80",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023318037.png",
            tags = {"4 Places"},
            description = "La berline sport la plus redoutée d'Europe. La M3 G80 Competition allie un 6 cylindres rageur à un châssis chirurgical — chaque virage est une victoire."
        },
        {
            name = "Hellcat F9",
            price = 150,
            spawnName = "HELLCATF9",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023321270.png",
            tags = {"4 Places"},
            description = "Du muscle américain à l'état brut. Le Hellcat F9 crache ses chevaux sans retenue — pour ceux qui veulent sentir la route trembler sous leurs pieds."
        },
        {
            name = "Tesla Model X",
            price = 150,
            spawnName = "modelx",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023324248.png",
            tags = {"4 Places"},
            description = "Le SUV électrique qui redéfinit le luxe familial. Portes Faucon, accélération foudroyante et habitacle futuriste — le Model X est dans une classe à part."
        },
        {
            name = "Lamborghini Urus Custom",
            price = 450,
            spawnName = "keyrus",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023327868.png",
            tags = {"4 Places"},
            description = "L'Urus, c'est déjà une bombe. En version Custom, c'est une déclaration de guerre. Personnalisée à l'extrême, aussi rare qu'irrésistible."
        },
        {
            name = "Classe S Maybach",
            price = 250,
            spawnName = "maybach",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023330839.png",
            tags = {"4 Places"},
            description = "Le summum du raffinement automobile. La Classe S Maybach transporte ses passagers dans un cocon de luxe absolu — bienvenue dans l'élite."
        },
        {
            name = "Tesla Model S",
            price = 150,
            spawnName = "models",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023333940.png",
            tags = {"4 Places"},
            description = "La berline électrique qui a tout inventé. La Model S allie un design intemporel à des performances de supercar — 0 à 100 en moins de 2 secondes en Plaid."
        },
        {
            name = "Rolls Royce Cullinan",
            price = 300,
            spawnName = "kln",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023337329.png",
            tags = {"4 Places"},
            description = "Le SUV des rois. Le Cullinan incarne le luxe absolu signé Rolls-Royce — intérieur en cuir sur-mesure, V12 silencieux, présence écrasante. Il ne conduit pas, il règne."
        },
        {
            name = "Fenyr SuperSport Néon",
            price = 300,
            spawnName = "wmfenyr",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023340496.png",
            tags = {"2 Places"},
            description = "Née des déserts de Dubaï, la Fenyr SuperSport est une bête de carbone et d'acier. 900 chevaux, 0 à 100 en 2,7 secondes, et une silhouette qui fend l'air comme une lame. La version Néon pousse le style encore plus loin — pour ceux qui veulent être vus avant même d'être entendus."
        },
        {
            name = "Ferrari 812",
            price = 400,
            spawnName = "f812",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023344106.png",
            tags = {"2 Places"},
            description = "La Ferrari 812 Superfast, c'est le chant du V12 atmosphérique poussé à son paroxysme — 800 chevaux, une montée en régime qui donne la chair de poule, et des lignes sculptées à Maranello avec obsession. La dernière grande GT à moteur avant de Ferrari. Une icône à part entière."
        },
        {
            name = "Ferrari LaFerrari Aperta",
            price = 250,
            spawnName = "gta5rp_veh_ferrari19",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023347195.png",
            tags = {"2 Places"},
            description = "La LaFerrari Aperta, c'est le Graal. Produite à seulement 209 exemplaires dans le monde, elle combine un V12 à un moteur électrique pour 963 chevaux sous un ciel ouvert. Rouler en Aperta, c'est ressentir la puissance absolue de Maranello sans aucune barrière entre vous et l'univers."
        },
        {
            name = "Ferrari SF90 Stradale",
            price = 350,
            spawnName = "sf90",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023350182.png",
            tags = {"2 Places"},
            description = "La SF90 Stradale représente le futur de Ferrari hybride, foudroyante, et redoutable. Avec ses 1 000 chevaux combinés et ses quatre roues motrices, elle catapulte de 0 à 100 en 2,5 secondes. Une technologie de Formule 1 mise à disposition de la route. L'avenir du cheval cabré est déjà là."
        },
    },
    weapons = {
        -- ══════════════════════════════════════════════
        -- AK 47
        -- ══════════════════════════════════════════════
        {
            name = "AK 47",
            price = 1000,
            spawnName = "WEAPON_ASSAULTRIFLE",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215731368.png",
            tags = {"RARE"},
            description = "AK 47 | 5.56",
            colors = {
                { label = "Noir", hex = "#1a1a1a", tint = 0 },
            }
        },
        -- ══════════════════════════════════════════════
        -- SR 47
        -- ══════════════════════════════════════════════
        {
            name = "SR 47",
            price = 450,
            spawnName = "WEAPON_SDVVSBLK_SR47",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215825292.png",
            tags = {"RARE"},
            description = "SR 47 | 5.56",
            colors = {
                { label = "Jaune",    hex = "#D4AF37", tint = 0, spawnName = "WEAPON_SDVVSY_SR47" },
                { label = "Blanc",    hex = "#F5F5F5", tint = 0, spawnName = "WEAPON_SDVVSW_SR47" },
                { label = "Rouge",    hex = "#A83232", tint = 0, spawnName = "WEAPON_SDVVSR_SR47" },
                { label = "Cyan",     hex = "#00b7e0", tint = 0, spawnName = "WEAPON_SDVVST_SR47" },
                { label = "Violet",   hex = "#6C4AA1", tint = 0, spawnName = "WEAPON_SDVVSPURP_SR47" },
                { label = "Rose",     hex = "#D97AAE", tint = 0, spawnName = "WEAPON_SDVVSPNK_SR47" },
                { label = "Orange",   hex = "#C96A2B", tint = 0, spawnName = "WEAPON_SDVVSO_SR47" },
                { label = "Vert",     hex = "#4E7A4A", tint = 0, spawnName = "WEAPON_SDVVSG_SR47" },
                { label = "Noir",     hex = "#1E1E1E", tint = 0, spawnName = "WEAPON_SDVVSBLK_SR47" },
                { label = "Bleu",     hex = "#3E5F99", tint = 0, spawnName = "WEAPON_SDVVSB_SR47" },
            }
        },
        -- ══════════════════════════════════════════════
        -- MPX
        -- ══════════════════════════════════════════════
        {
            name = "MPX",
            price = 400,
            spawnName = "WEAPON_SDVVSBLK_MPX",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215317362.png",
            tags = {"RARE"},
            description = "MPX | 9mm",
            colors = {
                { label = "Jaune",    hex = "#D4AF37", tint = 0, spawnName = "WEAPON_SDVVSY_MPX" },
                { label = "Blanc",    hex = "#F5F5F5", tint = 0, spawnName = "WEAPON_SDVVSW_MPX" },
                { label = "Rouge",    hex = "#A83232", tint = 0, spawnName = "WEAPON_SDVVSR_MPX" },
                { label = "Cyan",     hex = "#00b7e0", tint = 0, spawnName = "WEAPON_SDVVST_MPX" },
                { label = "Violet",   hex = "#6C4AA1", tint = 0, spawnName = "WEAPON_SDVVSPURP_MPX" },
                { label = "Rose",     hex = "#D97AAE", tint = 0, spawnName = "WEAPON_SDVVSPNK_MPX" },
                { label = "Orange",   hex = "#C96A2B", tint = 0, spawnName = "WEAPON_SDVVSO_MPX" },
                { label = "Vert",     hex = "#4E7A4A", tint = 0, spawnName = "WEAPON_SDVVSG_MPX" },
                { label = "Noir",     hex = "#1E1E1E", tint = 0, spawnName = "WEAPON_SDVVSBLK_MPX" },
                { label = "Bleu",     hex = "#3E5F99", tint = 0, spawnName = "WEAPON_SDVVSB_MPX" },
            }
        },
        -- ══════════════════════════════════════════════
        -- G19
        -- ══════════════════════════════════════════════
        {
            name = "G19",
            price = 350,
            spawnName = "WEAPON_SDVVSBLK_G19",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215431608.png",
            tags = {"RARE"},
            description = "G19 | 9mm",
            colors = {
                { label = "Jaune",    hex = "#D4AF37", tint = 0, spawnName = "WEAPON_SDVVSY_G19" },
                { label = "Blanc",    hex = "#F5F5F5", tint = 0, spawnName = "WEAPON_SDVVSW_G19" },
                { label = "Rouge",    hex = "#A83232", tint = 0, spawnName = "WEAPON_SDVVSR_G19" },
                { label = "Cyan",     hex = "#00b7e0", tint = 0, spawnName = "WEAPON_SDVVST_G19" },
                { label = "Violet",   hex = "#6C4AA1", tint = 0, spawnName = "WEAPON_SDVVSPURP_G19" },
                { label = "Rose",     hex = "#D97AAE", tint = 0, spawnName = "WEAPON_SDVVSPNK_G19" },
                { label = "Orange",   hex = "#C96A2B", tint = 0, spawnName = "WEAPON_SDVVSO_G19" },
                { label = "Vert",     hex = "#4E7A4A", tint = 0, spawnName = "WEAPON_SDVVSG_G19" },
                { label = "Noir",     hex = "#1E1E1E", tint = 0, spawnName = "WEAPON_SDVVSBLK_G19" },
                { label = "Bleu",     hex = "#3E5F99", tint = 0, spawnName = "WEAPON_SDVVSB_G19" },
            }
        },
        -- ══════════════════════════════════════════════
        -- G17
        -- ══════════════════════════════════════════════
        {
            name = "G17",
            price = 350,
            spawnName = "WEAPON_SDVVSBLK_G17",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215553898.png",
            tags = {"RARE"},
            description = "G17 | 9mm",
            colors = {
                { label = "Jaune",    hex = "#D4AF37", tint = 0, spawnName = "WEAPON_SDVVSY_G17" },
                { label = "Blanc",    hex = "#F5F5F5", tint = 0, spawnName = "WEAPON_SDVVSW_G17" },
                { label = "Rouge",    hex = "#A83232", tint = 0, spawnName = "WEAPON_SDVVSR_G17" },
                { label = "Cyan",     hex = "#00b7e0", tint = 0, spawnName = "WEAPON_SDVVST_G17" },
                { label = "Violet",   hex = "#6C4AA1", tint = 0, spawnName = "WEAPON_SDVVSPURP_G17" },
                { label = "Rose",     hex = "#D97AAE", tint = 0, spawnName = "WEAPON_SDVVSPNK_G17" },
                { label = "Orange",   hex = "#C96A2B", tint = 0, spawnName = "WEAPON_SDVVSO_G17" },
                { label = "Vert",     hex = "#4E7A4A", tint = 0, spawnName = "WEAPON_SDVVSG_G17" },
                { label = "Noir",     hex = "#1E1E1E", tint = 0, spawnName = "WEAPON_SDVVSBLK_G17" },
                { label = "Bleu",     hex = "#3E5F99", tint = 0, spawnName = "WEAPON_SDVVSB_G17" },
            }
        },
        -- ══════════════════════════════════════════════
        -- DRAC
        -- ══════════════════════════════════════════════
        {
            name = "DRAC",
            price = 450,
            spawnName = "WEAPON_SDVVSBLK_DRAC",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215617611.png",
            tags = {"RARE"},
            description = "DRACO | 5.56",
            colors = {
                { label = "Jaune",    hex = "#D4AF37", tint = 0, spawnName = "WEAPON_SDVVSY_DRAC" },
                { label = "Blanc",    hex = "#F5F5F5", tint = 0, spawnName = "WEAPON_SDVVSW_DRAC" },
                { label = "Rouge",    hex = "#A83232", tint = 0, spawnName = "WEAPON_SDVVSR_DRAC" },
                { label = "Cyan",     hex = "#00b7e0", tint = 0, spawnName = "WEAPON_SDVVST_DRAC" },
                { label = "Violet",   hex = "#6C4AA1", tint = 0, spawnName = "WEAPON_SDVVSPURP_DRAC" },
                { label = "Rose",     hex = "#D97AAE", tint = 0, spawnName = "WEAPON_SDVVSPNK_DRAC" },
                { label = "Orange",   hex = "#C96A2B", tint = 0, spawnName = "WEAPON_SDVVSO_DRAC" },
                { label = "Vert",     hex = "#4E7A4A", tint = 0, spawnName = "WEAPON_SDVVSG_DRAC" },
                { label = "Noir",     hex = "#1E1E1E", tint = 0, spawnName = "WEAPON_SDVVSBLK_DRAC" },
                { label = "Bleu",     hex = "#3E5F99", tint = 0, spawnName = "WEAPON_SDVVSB_DRAC" },
            }
        },
        -- ══════════════════════════════════════════════
        -- BAT
        -- ══════════════════════════════════════════════
        {
            name = "BATTE",
            price = 400,
            spawnName = "WEAPON_SDVVSBLK_BAT",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215706310.png",
            tags = {"RARE"},
            description = "BATTE",
            colors = {
                { label = "Jaune",    hex = "#D4AF37", tint = 0, spawnName = "WEAPON_SDVVSY_BAT" },
                { label = "Blanc",    hex = "#F5F5F5", tint = 0, spawnName = "WEAPON_SDVVSW_BAT" },
                { label = "Rouge",    hex = "#A83232", tint = 0, spawnName = "WEAPON_SDVVSR_BAT" },
                { label = "Cyan",     hex = "#00b7e0", tint = 0, spawnName = "WEAPON_SDVVST_BAT" },
                { label = "Violet",   hex = "#6C4AA1", tint = 0, spawnName = "WEAPON_SDVVSPURP_BAT" },
                { label = "Rose",     hex = "#D97AAE", tint = 0, spawnName = "WEAPON_SDVVSPNK_BAT" },
                { label = "Orange",   hex = "#C96A2B", tint = 0, spawnName = "WEAPON_SDVVSO_BAT" },
                { label = "Vert",     hex = "#4E7A4A", tint = 0, spawnName = "WEAPON_SDVVSG_BAT" },
                { label = "Noir",     hex = "#1E1E1E", tint = 0, spawnName = "WEAPON_SDVVSBLK_BAT" },
                { label = "Bleu",     hex = "#3E5F99", tint = 0, spawnName = "WEAPON_SDVVSB_BAT" },
            }
        },
        -- ══════════════════════════════════════════════
        -- ARP
        -- ══════════════════════════════════════════════
        {
            name = "ARP",
            price = 400,
            spawnName = "WEAPON_SDVVSBLK_ARP",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215643080.png",
            tags = {"RARE"},
            description = "ARP | 5.56",
            colors = {
                { label = "Jaune",    hex = "#D4AF37", tint = 0, spawnName = "WEAPON_SDVVSY_ARP" },
                { label = "Blanc",    hex = "#F5F5F5", tint = 0, spawnName = "WEAPON_SDVVSW_ARP" },
                { label = "Rouge",    hex = "#A83232", tint = 0, spawnName = "WEAPON_SDVVSR_ARP" },
                { label = "Cyan",     hex = "#00b7e0", tint = 0, spawnName = "WEAPON_SDVVST_ARP" },
                { label = "Violet",   hex = "#6C4AA1", tint = 0, spawnName = "WEAPON_SDVVSPURP_ARP" },
                { label = "Rose",     hex = "#D97AAE", tint = 0, spawnName = "WEAPON_SDVVSPNK_ARP" },
                { label = "Orange",   hex = "#C96A2B", tint = 0, spawnName = "WEAPON_SDVVSO_ARP" },
                { label = "Vert",     hex = "#4E7A4A", tint = 0, spawnName = "WEAPON_SDVVSG_ARP" },
                { label = "Noir",     hex = "#1E1E1E", tint = 0, spawnName = "WEAPON_SDVVSBLK_ARP" },
                { label = "Bleu",     hex = "#3E5F99", tint = 0, spawnName = "WEAPON_SDVVSB_ARP" },
            }
        },
        -- ══════════════════════════════════════════════
        -- COUTEAUX
        -- ══════════════════════════════════════════════
        {
            name = "BUTTERFLY DEAD",
            price = 100,
            spawnName = "WEAPON_BF_CRIMSONWEB",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030759989.png",
            tags = {"RARE"},
            description = "",
            colors = {
                { label = "Rouge",    hex = "#A83232", tint = 0, spawnName = "WEAPON_BF_CRIMSONWEB" },
            }
        },
        {
            name = "BUTTERFLY",
            price = 100,
            spawnName = "WEAPON_BF_DAMASCUSSTEEL",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030741406.png",
            tags = {"RARE"},
            description = "",
            colors = {
                { label = "Argent",    hex = "#777777", tint = 0, spawnName = "WEAPON_BF_DAMASCUSSTEEL" },
            }
        },
        {
            name = "M9 BAYONET",
            price = 100,
            spawnName = "WEAPON_M9_BLACKLAMINATE",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030735020.png",
            tags = {"RARE"},
            description = "",
            colors = {
                { label = "Noir",    hex = "#000000", tint = 0, spawnName = "WEAPON_M9_BLACKLAMINATE" },
            }
        },
        {
            name = "M9 BAYONET BLOOD",
            price = 100,
            spawnName = "WEAPON_M9_CRIMSONWEB",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030744266.png",
            tags = {"RARE"},
            description = "",
            colors = {
                { label = "Rouge",    hex = "#A83232", tint = 0, spawnName = "WEAPON_M9_CRIMSONWEB" },
            }
        },
        {
            name = "M9 BAYONET COUCHER DU SOLEIL",
            price = 100,
            spawnName = "WEAPON_M9_FADE",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030756762.png",
            tags = {"RARE"},
            description = "",
            colors = {
                { label = "Couleur Chaude",    hex = "#ffb144", tint = 0, spawnName = "WEAPON_M9_FADE" },
            }
        },
        {
            name = "M9 BAYONET CYAN",
            price = 100,
            spawnName = "WEAPON_M9_GDEMERALD",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030738330.png",
            tags = {"RARE"},
            description = "",
            colors = {
                { label = "Emeraulde",    hex = "#00ff91", tint = 0, spawnName = "WEAPON_M9_GDEMERALD" },
            }
        },
        {
            name = "M9 BAYONET ÉDITION PANDORA",
            price = 100,
            spawnName = "WEAPON_M9_GDP1",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030803444.png",
            tags = {"RARE"},
            description = "",
            colors = {
                { label = "Pandora",    hex = "#002261", tint = 0, spawnName = "WEAPON_M9_GDP1" },
            }
        },
    },
    caisses = {
        {
            name = "Caisse",
            price = 50,
            spawnName = "caisse1",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Banniere_VIP/image_2026-05-16_042328938.png",
            tags = {"NO PROMO"},
            description = "Caisse aleatoire.",
            possible_items = {
                { name = "ARP Rouge VVS", type = "weapon", spawnName = "WEAPON_SDVVSBLK_ARP", image = "https://cdn.discordapp.com/attachments/1035378520785952828/1503174269738422272/image_15.png?ex=6a0263a1&is=6a011221&hm=10a19e8c0956bef1f9d45a6ffb608635ff55faab0f5bf09fde49ed2367b78954&", rarity = "legendary" },
                { name = "Argent", type = "money", amount = 7000, image = "https://cdn.discordapp.com/attachments/1035378520785952828/1503180262702321714/money.png?ex=6a026936&is=6a0117b6&hm=1623cc5586b4773f3284a031c50f8e31c8c57e40526d03dffb941117fee445c0&", rarity = "epic" },
                { name = "Golf 8 GTI", type = "vehicle", spawnName = "golf8gti", image = "https://cdn.discordapp.com/attachments/1500982227935297546/1501236781348032622/IMG_4638.png?ex=69fb5734&is=69fa05b4&hm=170dcbe4eb1c4607ec291c446df60550ff6ddcea02e676f164ce6cab376b193e&", rarity = "epic" },
                { name = "Munitions 9mm", type = "item", spawnName = "ammo-9", count = 6, image = "https://cdn.discordapp.com/attachments/1035378520785952828/1503196343827435732/ammo-9.png?ex=6a027830&is=6a0126b0&hm=f06a9685629e3d07c7638afdf1579ae0031fd7e16d9e89d955f550790f2173d0&", rarity = "rare" },
                { name = "Couteau", type = "weapon", spawnName = "WEAPON_KNIFE", image = "https://cdn.discordapp.com/attachments/1035378520785952828/1503200412197585027/WEAPON_KNIFE.png?ex=6a027bfa&is=6a012a7a&hm=b16f47d8707d667f99b3280f66e615597ad4d11e45144f79bbd6bc307b1739fd&", rarity = "uncommon" },
                { name = "Eau", type = "item", spawnName = "water", count = 3, image = "https://cdn.discordapp.com/attachments/1035378520785952828/1503200411937407026/water.png?ex=6a027bfa&is=6a012a7a&hm=77c817d69ea9ef5e3e8c9021a13333e843dc6905a33645fb1aa2c0cf4a5eb3ec&", rarity = "common" },
            }
        },
        {
        name = "Caisse Prestige",
        price = 150,
        spawnName = "caisse_prestige",
        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Banniere_VIP/image_2026-05-16_042328938.png",
        tags = {"NOUVEAU"},
        description = "Une caisse d'exception réservée aux audacieux. Véhicules rares, armes VVS, argent et bien plus — chaque ouverture est un événement.",
        possible_items = {

            -- ══════════════════════════
            -- LEGENDARY
            -- ══════════════════════════
            {
                name = "Bugatti Chiron 2019",
                type = "vehicle",
                spawnName = "2019chiron",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023238755.png",
                rarity = "legendary"
            },
            {
                name = "Brabus G900 6x6",
                type = "vehicle",
                spawnName = "g900przemo6x6",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023258153.png",
                rarity = "legendary"
            },
            {
                name = "Ferrari SF90 Stradale",
                type = "vehicle",
                spawnName = "sf90",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023350182.png",
                rarity = "legendary"
            },

            -- ══════════════════════════
            -- EPIC
            -- ══════════════════════════
            {
                name = "Lamborghini Urus Custom",
                type = "vehicle",
                spawnName = "keyrus",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023327868.png",
                rarity = "epic"
            },
            {
                name = "Draco VVS Violet",
                type = "weapon",
                spawnName = "WEAPON_SDVVSPURP_DRAC",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215617611.png",
                rarity = "epic"
            },
            {
                name = "ARP VVS Rouge",
                type = "weapon",
                spawnName = "WEAPON_SDVVSR_ARP",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215643080.png",
                rarity = "epic"
            },
            {
                name = "Argent",
                type = "money",
                amount = 25000,
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041127483.png",
                rarity = "epic"
            },

            -- ══════════════════════════
            -- RARE
            -- ══════════════════════════
            {
                name = "BMW M3 G80 Competition",
                type = "vehicle",
                spawnName = "m3g80",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023318037.png",
                rarity = "rare"
            },
            {
                name = "MPX VVS Cyan",
                type = "weapon",
                spawnName = "WEAPON_SDVVST_MPX",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215317362.png",
                rarity = "rare"
            },
            {
                name = "SR 47 VVS Bleu",
                type = "weapon",
                spawnName = "WEAPON_SDVVSB_SR47",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215825292.png",
                rarity = "rare"
            },
            {
                name = "M9 Bayonet Coucher du Soleil",
                type = "weapon",
                spawnName = "WEAPON_M9_FADE",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030756762.png",
                rarity = "rare"
            },
            {
                name = "Argent",
                type = "money",
                amount = 10000,
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041127483.png",
                rarity = "rare"
            },

            -- ══════════════════════════
            -- UNCOMMON
            -- ══════════════════════════
            {
                name = "Golf 8 GTI",
                type = "vehicle",
                spawnName = "golf8gti",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023305133.png",
                rarity = "uncommon"
            },
            {
                name = "G19 VVS Noir",
                type = "weapon",
                spawnName = "WEAPON_SDVVSBLK_G19",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/image_2026-05-14_215431608.png",
                rarity = "uncommon"
            },
            {
                name = "Butterfly Knife",
                type = "weapon",
                spawnName = "WEAPON_BF_DAMASCUSSTEEL",
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030741406.png",
                rarity = "uncommon"
            },
            {
                name = "Argent",
                type = "money",
                amount = 4000,
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041127483.png",
                rarity = "uncommon"
            },
            {
                name = "Munitions 9mm",
                type = "item",
                spawnName = "ammo-9",
                count = 8,
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041048116.png",
                rarity = "common"
            },

            -- ══════════════════════════
            -- COMMON
            -- ══════════════════════════
            {
                name = "Argent",
                type = "money",
                amount = 1500,
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041127483.png",
                rarity = "common"
            },
            {
                name = "Munitions 5.56",
                type = "item",
                spawnName = "ammo-rifle",
                count = 6,
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041051089.png",
                rarity = "common"
            },
            {
                name = "Munitions 9mm",
                type = "item",
                spawnName = "ammo-9",
                count = 4,
                image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041048116.png",
                rarity = "common"
            },
        }
    },
},

    packs = {
        {
            name = "Arabian Night",
            price = 650,
            spawnName = "arabian_night",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Banniere_VIP/image_2026-05-16_040402360.png",
            tags = {"BEST PACK"},
            description = "Plongez dans l’univers luxueux d’Arabian Nights, un pack exclusif pensé pour les joueurs qui veulent se démarquer. Entre la puissante Quan Hawk Diamon, le Draco Rouge VVS et son chargeur tambour, ce pack réunit style, prestige et puissance dans une seule offre incontournable.",
            content = {
                vehicles = {
                    {
                        name = "2022 G63",
                        model = "22g63",
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023226486.png"
                    }
                },
                weapons = {
                    {
                        name = "Draco Rouge VVS",
                        model = "WEAPON_SDVVSR_DRAC",
                        count = 1,
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_042005348.png"
                    },
                    {
                        name = "Chargeur Tambour",
                        model = "sd_vvsdrac_drum",
                        count = 1,
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_042012020.png"
                    },
                },
                items = {
                    {
                        name = "Argent",
                        item = "money",
                        count = 20000,
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041127483.png"
                    },
                }
            }
        },
        {
            name = "Pack Emeraude",
            price = 400,
            spawnName = "pack_emeraude",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Banniere_VIP/image_2026-05-16_040353246.png",
            tags = {"BEST PACK"},
            description = "Plongez dans l’univers des pierres précieuses verdatre, un pack exclusif pensé pour les joueurs qui veulent se démarquer. Entre la puissante Quan Hawk Diamon, le Draco Rouge VVS et son chargeur tambour, ce pack réunit style, prestige et puissance dans une seule offre incontournable.",
            content = {
                vehicles = {
                    {
                        name = "GT 63s AMG",
                        model = "gt63",
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023308329.png"
                    }
                },
                weapons = {
                    {
                        name = "G19 (VERT)",
                        model = "WEAPON_SDVVSG_G19",
                        count = 1,
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041539575.png"
                    },
                    {
                        name = "Chargeur Tambour",
                        model = "sd_vvs9mm_drum",
                        count = 1,
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041547139.png"
                    },
                },
                items = {
                    {
                        name = "Argent",
                        item = "money",
                        count = 5000,
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041127483.png"
                    },
                }
            }
        },
        {
            name = "Pack De l'Ancien",
            price = 300,
            spawnName = "pack_delancien",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Banniere_VIP/image_2026-05-16_040408459.png",
            tags = {"BEST PACK"},
            description = "Plongez dans l’univers des anciens, un pack exclusif pensé pour les joueurs qui veulent se démarquer. Entre la puissante Quan Hawk Diamon, le Draco Rouge VVS et son chargeur tambour, ce pack réunit style, prestige et puissance dans une seule offre incontournable.",
            content = {
                vehicles = {
                    {
                        name = "Ninja H2",
                        model = "ninjah2",
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Vhicules_VIP/image_2026-05-15_023311351.png"
                    }
                },
                weapons = {
                    {
                        name = "M9 BAYONET",
                        model = "WEAPON_M9_BLACKLAMINATE",
                        count = 1,
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/couteau_VIP/image_2026-05-15_030735020.png"
                    },
                },
                items = {
                    {
                        name = "Argent",
                        item = "money",
                        count = 2000,
                        image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Items_VIP/image_2026-05-16_041127483.png"
                    },
                }
            }
        },
    },
    vip = {
        {
            name = "Pass VIP Royal",
            price = 550,
            spawnName = "vip_royal",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Banniere_VIP/image_2026-05-16_040258306.png",
            tags = {"30 JOURS"},
            description = "Accédez aux avantages VIP Royal pendant 30 jours."
        },
        {
            name = "Pass VIP Diamant",
            price = 350,
            spawnName = "vip_diamant",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Banniere_VIP/image_2026-05-16_040258306.png",
            tags = {"30 JOURS"},
            description = "Accédez aux avantages VIP Diamant pendant 30 jours."
        },
        {
            name = "Pass VIP Bulle",
            price = 150,
            spawnName = "vip_bulle",
            image = "https://r2.fivemanage.com/fCW0Rvc9pRWBmzF4vysVd/Banniere_VIP/image_2026-05-16_040258306.png",
            tags = {"30 JOURS"},
            description = "Accédez aux avantages VIP Bulle pendant 30 jours."
        },
    },
    coins = {
        {
            name = "Acheter des Biscuits",
            price = 0,
            spawnName = "buy_coins",
            image = "",
            tags = {"DISCORD"},
            description = "Pour obtenir des biscuits, créez un ticket sur notre Discord : https://discord.gg/8kHqZFMGtz"
        }
    },
    admin = {
        {
            name = "Ajouter biscuits",
            spawnName = "add_coins",
            image = "",
            tags = {"ADMIN"},
            description = "Ajouter des biscuits à un joueur",
            adminAction = "add"
        },
        {
            name = "Retirer biscuits",
            spawnName = "remove_coins",
            image = "",
            tags = {"ADMIN"},
            description = "Retirer des biscuits à un joueur",
            adminAction = "remove"
        },
        {
            name = "Gestion VIP",
            spawnName = "manage_vip",
            image = "",
            tags = {"ADMIN"},
            description = "Attribuer un VIP directement à un joueur ou générer un code VIP à lui transmettre.",
            adminAction = "vip"
        }
    }
}

Config.VipSalary = {
    Enabled = true,
 
    -- Intervalle entre chaque versement, en MINUTES
    IntervalMinutes = 30,
 
    -- Type de compte ESX sur lequel verser l'argent
    -- "money" = argent liquide en jeu  |  "bank" = compte bancaire
    AccountType = "money",
 
    -- Système de notification côté client
    -- "esx"    = ESX.ShowNotification (natif, pas de mise en forme)
    -- "ox_lib" = lib.notify via ox_lib (supporte position, icône, durée)
    NotifySystem = "ox_lib",
 
    -- Notifier le joueur à chaque versement
    NotifyPlayer = true,
 
    -- ── ESX : message brut (pas de HTML, ~g~ ~w~ etc.) ──────────
    -- %d = montant, %s = label du niveau VIP
    NotificationMessage = "[VIP] Vous avez reçu %d AED en liquide (%s)",
 
    -- ── ox_lib : paramètres de lib.notify ───────────────────────
    -- title   : titre de la notif
    -- %d et %s disponibles dans description (montant, label VIP)
    OxNotify = {
        title       = "💰 Salaire VIP",
        description = "Vous avez reçu <span style='color:#FFD700'>%d AED</span> en liquide <i>(%s)</i>",
        type        = "success",   -- "success" | "error" | "warning" | "info"
        duration    = 6000,        -- durée en ms
        position    = "top-right", -- "top-right" | "top-left" | "bottom-right" | "bottom-left" | "top-center" | "bottom-center"
        icon        = "money-bill-wave",  -- icône Font Awesome (sans le préfixe fa-)
    },
 
    -- Salaire par niveau VIP (montant en $ versé à chaque intervalle)
    -- Les clés doivent correspondre aux spawnName définis dans Config.Items.vip[]
    Levels = {
        vip_bulle = {
            label  = "VIP Bulle",
            amount = 70,
        },
        vip_diamant = {
            label  = "VIP Diamant",
            amount = 105,
        },
        vip_royal = {
            label  = "VIP Royal",
            amount = 175,
        },
    },
}

-- Preview location
Config.PreviewLocation = {
    coords = vector4(-1819.4130, -3261.4158, 167.2638, 240.0721),
    camera = { offset = vector3(-1819.4130, -3261.4158, 167.2638), fov = 50.0 }
}

-- Permissions
Config.Permissions = { addCredits = 'admin' }

-- Database
Config.Database = { tableName = 'user_credits', vehicleTable = 'owned_vehicles' }

-- weapons as items?
Config.WeaponItem = true -- TRUE = ITEM & FALSE = /giveweapons

Config.Webhooks = {
    Enabled = true,
 
    URLs = {
        -- Logs admin : ajout/retrait crédits, attribution/révocation VIP directe
        AdminActions = "https://discord.com/api/webhooks/1503239715623796786/1MoluaY0E9u8l1kJZTZ8kV5VvZ3f610CERePWUlImWeKRKzSUZZvkIgSBImtDsdQkHyU",
 
        -- Logs achats boutique, ouvertures de caisses, codes VIP utilisés par les joueurs
        Purchases    = "https://discord.com/api/webhooks/1503239715623796786/1MoluaY0E9u8l1kJZTZ8kV5VvZ3f610CERePWUlImWeKRKzSUZZvkIgSBImtDsdQkHyU",
 
        -- Logs inventaire : réclamations et remboursements d'items
        Inventory    = "https://discord.com/api/webhooks/1503239715623796786/1MoluaY0E9u8l1kJZTZ8kV5VvZ3f610CERePWUlImWeKRKzSUZZvkIgSBImtDsdQkHyU",
 
        -- Logs salaire VIP : versements automatiques (laisser "" pour désactiver)
        VipSalary    = "https://discord.com/api/webhooks/1503239715623796786/1MoluaY0E9u8l1kJZTZ8kV5VvZ3f610CERePWUlImWeKRKzSUZZvkIgSBImtDsdQkHyU",
 
        -- Logs génération de codes VIP par les admins
        VipCodes     = "https://discord.com/api/webhooks/1503239715623796786/1MoluaY0E9u8l1kJZTZ8kV5VvZ3f610CERePWUlImWeKRKzSUZZvkIgSBImtDsdQkHyU",
    },
 
    Colors = {
        AdminAdd    = 3066993,   -- vert
        AdminRemove = 15158332,  -- rouge
        Purchase    = 3447003,   -- bleu
        Claim       = 10181046,  -- violet
        Refund      = 15844367,  -- orange
        VipSalary   = 16766720,  -- or
        VipGrant    = 16766720,  -- or
        VipRevoke   = 15158332,  -- rouge
        VipCode     = 3447003,   -- bleu
    },
 
    BotName   = "BOUTIQUE",
    BotAvatar = ""
}

-- Rarity Order
-- 'legendary': 0,
-- 'epic': 1,
-- 'rare': 2,
-- 'uncommon': 3,
-- 'common': 4
