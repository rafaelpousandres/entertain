# -*- coding: utf-8 -*-
TAGLINE = {'en': 'Life is gathering around a table', 'ca': "La vida és reunir-se al voltant d'una taula", 'es': 'La vida es reunirse alrededor de una mesa'}

VERSION = 'v1.0.35'

# Web manual (GitHub Pages, docs/manual/) — the App Store Support URL. Apple
# requires the support page to offer a way to contact the developer, so every
# language carries the contact line at the top and a closing contact chapter.
SUPPORT_EMAIL = 'rafael.pous@gmail.com'
WEB = {
    'en': {
        'page_title': 'User manual · Entertain',
        'contact_line': 'Help and contact',
        'languages': 'Language',
        'contact_title': 'Help and contact',
        'contact_body': ("Have a question, found a problem or want to send us a comment? Write to us at "
                         "{email} and we'll reply by email. You can also send us ideas from the "
                         "suggestions box in Settings."),
    },
    'ca': {
        'page_title': "Manual d'usuari · Entertain",
        'contact_line': 'Ajuda i contacte',
        'languages': 'Idioma',
        'contact_title': 'Ajuda i contacte',
        'contact_body': ("Tens algun dubte, has trobat un problema o vols fer-nos arribar un comentari? "
                         "Escriu-nos a {email} i et respondrem per correu. També pots enviar-nos "
                         "idees des de la caixa de suggeriments de Configuració."),
    },
    'es': {
        'page_title': 'Manual de usuario · Entertain',
        'contact_line': 'Ayuda y contacto',
        'languages': 'Idioma',
        'contact_title': 'Ayuda y contacto',
        'contact_body': ("¿Tienes alguna duda, has encontrado un problema o quieres enviarnos un "
                         "comentario? Escríbenos a {email} y te responderemos por correo. También "
                         "puedes enviarnos ideas desde el buzón de sugerencias de Configuración."),
    },
}

STARTER = {
    'en': {
        'doc_title': 'Getting started guide',
        'intro': "With Entertain you organise meals and gatherings at home, from the idea to the table. First you build your catalog of dishes, drinks and ingredients; then you put together the menu for each event, invite your guests, and get the shopping list already calculated and grouped by supplier. Everything you create is reusable, so the more you use the app, the faster it gets. Start with the catalog — it's the foundation of everything.",
        'sections': [
            (1, 'The catalog — the foundation', None, 'green',
             'Your reusable pantry, and the heart of Entertain. Here you create dishes (cooked at home or bought ready-made), drinks, ingredients and your suppliers — butcher, fishmonger, greengrocer, bakery. You set it all up once and reuse it across every event, instead of starting from scratch each time. Mark each ingredient as vegan, vegetarian or gluten-free, and dishes inherit the classification from their ingredients automatically, so you always know who can eat what.'),
            (2, 'Create dishes with AI', 'with AI', 'orange',
             'The fastest way to fill the catalog. Type a name or a short description — even a vague one — and the assistant builds a complete card for you: the ingredient list with quantities, the number of servings, the step-by-step preparation, and even a photo. You review it, adjust anything you like, and save. From then on the dish is yours, and you can edit it like any other whenever it suits you. When it creates new ingredients, it proposes their dietary attributes too.'),
            (3, 'Create a whole menu with AI', 'with AI', 'orange',
             "When you don't know where to start a menu, let the AI propose the whole thing. Answer a few quick questions about the event — the kind of meal, the formality, any dietary needs — and add anything else in free text. You get a complete proposal that mixes dishes already in your catalog, brand-new made-to-measure dishes, and drinks to go with them. You review it calmly and choose what to accept; it completes the menu without ever replacing what you already had."),
            (4, 'Photos', 'Pexels', 'orange',
             "A good picture makes the whole catalog come alive, and photos appear in the menu and the summary sheet too. Add them to your dishes, drinks and ingredients in three ways: take one on the spot with the camera, pick one from your phone's gallery, or search Pexels — a bank of free, professional photos — without ever leaving the app. The search pre-fills the name in your language and in English at once, so you find more and better results every time."),
            (5, 'The catalog in your language', None, 'green',
             "Entertain speaks Catalan, Spanish and English, all at the same time. When you write the name of a dish, drink or ingredient in your own language, the app fills in the other two automatically, so you never type the same thing three times. After that, each person sees the whole catalog in the language set on their phone. It's especially handy if you share the organising with someone who speaks another language, or if you're cooking for international guests."),
            (6, 'Filter the catalog', None, 'green',
             "As your catalog grows, the filters help you find exactly what you're after in a moment. Filter the dishes by their dietary attributes — vegan, vegetarian or gluten-free, which combine — or by whether they're cooked at home or bought ready-made. That way you can build a menu with your guests' specific needs in mind, or quickly locate that ready-made dish you loved and want to order again. Dishes with an unknown classification stay out of positive filters, so there's no false guarantee."),
            (7, 'Create an event', None, 'green',
             "An event is any meal or gathering — a birthday dinner, a Christmas lunch, a barbecue in the garden. Give it a name, a date and time, a place, the number of people coming, and the servings format: an individual plate each, or dishes to share. These details are the foundation everything else builds on: the menu you'll put together, the guest list you'll manage, and the quantities Entertain calculates for you. You can also duplicate a whole event later, ideal for celebrations you repeat."),
            (8, 'Build the menu', None, 'green',
             "With the event created, fill its menu with dishes and drinks from your catalog, or create new ones on the fly without losing your place. Entertain scales every quantity automatically to the number of guests you've set, so the menu is always right for your group — and you can fine-tune each dish's servings for that event only. Courses always appear in their natural order — aperitifs, starters, mains, desserts, then drinks — so the menu reads cleanly wherever you see it."),
            (9, 'Guests and invitations', None, 'orange',
             "Keep each event's guest list on the Guests tab, adding people by hand or straight from your phone contacts. Set each one's status — pending, confirmed or excused — shown in a clear traffic-light colour, with a notice if you confirm more people than planned. Send invitations through your usual channel: WhatsApp, SMS or email. Each invitation can carry a personal link, so guests confirm or decline themselves from a tiny web page — and even report their dietary restrictions — flowing straight back into your list."),
            (10, 'The shopping', None, 'green',
             'The last step is already solved for you. From the menu, Entertain generates the shopping list grouped by supplier, with every quantity already calculated for your number of guests — nothing to add up by hand. It works in two modes on the same list: Orders, where you prepare a ready-to-send order message for each supplier through your usual channel; and In person, a simple checklist you tick off as you pick things up walking the shop. The pantry holds what you already have at home.'),
            (11, 'The summary sheet', None, 'orange',
             "From any event you can generate a summary sheet: a self-contained PDF that gathers the whole event in one place. It brings together the event data, the guest list, the full menu with every recipe and ingredient, the drinks, and the shopping list grouped by supplier — all with photos and the Entertain look. It's perfect to print and keep in the kitchen while you cook, or to share with whoever is helping you organise. The file is even named after your event, ready to file or send."),
        ],
        'footer': "Want all the details? See the full User manual.   On every screen you'll find the ? icon with explanations.   Got a suggestion? Send it from Settings › Suggestions.   Stock photos provided by Pexels.",
    },
    'ca': {
        'doc_title': 'Guia de primers passos',
        'intro': "Amb Entertain organitzes àpats i reunions a casa, de la idea a la taula. Primer prepares el teu catàleg de plats, begudes i ingredients; després muntes el menú de cada esdeveniment, hi convides la gent i obtens la llista de la compra ja calculada i agrupada per proveïdor. Tot el que crees es reutilitza, així que com més fas servir l'app, més ràpid et va. Comença pel catàleg —és la base de tot.",
        'sections': [
            (1, 'El catàleg — la base', None, 'green',
             "El teu rebost reutilitzable, i el cor d'Entertain. Aquí crees plats (cuinats a casa o comprats fets), begudes, ingredients i els teus proveïdors —carnisseria, peixateria, fruiteria, forn. Ho prepares tot un cop i ho reutilitzes a tots els esdeveniments, en lloc de començar de zero cada vegada. Marca cada ingredient com a vegà, vegetarià o sense gluten, i els plats hereten la classificació dels seus ingredients automàticament, així sempre saps qui pot menjar què."),
            (2, 'Crea plats amb IA', 'amb IA', 'orange',
             "La manera més ràpida d'omplir el catàleg. Escriu un nom o una breu descripció —fins i tot vaga— i l'assistent et prepara una fitxa completa: la llista d'ingredients amb les quantitats, el nombre de racions, la preparació pas a pas i fins i tot una foto. Ho revises, ajustes el que vulguis i ho deses. A partir d'aquí el plat és teu, i l'edites com qualsevol altre quan et convingui. Quan crea ingredients nous, també et proposa els seus atributs dietètics."),
            (3, 'Crea un menú sencer amb IA', 'amb IA', 'orange',
             "Quan no saps per on començar un menú, deixa que l'IA te'l proposi sencer. Respon unes preguntes ràpides sobre l'esdeveniment —el tipus d'àpat, la formalitat, les necessitats dietètiques— i afegeix el que vulguis en text lliure. Obtens una proposta completa que barreja plats que ja tens al catàleg, plats nous fets a mida, i begudes per acompanyar. La revises amb calma i tries què acceptes; completa el menú sense reemplaçar mai el que ja hi tenies."),
            (4, 'Fotos', 'Pexels', 'orange',
             "Una bona imatge fa que tot el catàleg entri pels ulls, i les fotos també apareixen al menú i al full resum. Posa-les als teus plats, begudes i ingredients de tres maneres: fes-la al moment amb la càmera, tria'n una de la galeria del telèfon, o cerca a Pexels —un banc de fotos professionals i gratuïtes— sense sortir de l'app. La cerca preomple el nom en el teu idioma i en anglès alhora, així trobes més i millors resultats cada vegada."),
            (5, 'El catàleg en el teu idioma', None, 'green',
             "Entertain parla català, castellà i anglès, tots alhora. Quan escrius el nom d'un plat, una beguda o un ingredient en el teu idioma, l'app omple els altres dos automàticament, així no escrius mai la mateixa cosa tres vegades. Després, cada persona veu tot el catàleg en l'idioma que té configurat al telèfon. És especialment pràctic si comparteixes l'organització amb algú que parla una altra llengua, o si cuines per a convidats internacionals."),
            (6, 'Filtra el catàleg', None, 'green',
             "A mesura que el catàleg creix, els filtres t'ajuden a trobar exactament el que busques en un moment. Filtra els plats pels seus atributs dietètics —vegà, vegetarià o sense gluten, que es combinen— o per si són cuinats a casa o comprats fets. Així pots muntar un menú tenint present les necessitats concretes dels teus convidats, o localitzar de pressa aquell plat comprat que et va encantar i vols tornar a encarregar. Els plats amb classificació desconeguda no surten als filtres positius, per no donar falses garanties."),
            (7, 'Crea un esdeveniment', None, 'green',
             "Un esdeveniment és qualsevol àpat o reunió —un sopar d'aniversari, un dinar de Nadal, una calçotada al jardí. Posa-li un nom, una data i hora, un lloc, el nombre de persones que vindran, i el format de racions: un plat individual per cap, o plats per compartir. Aquests detalls són la base sobre la qual es construeix tota la resta: el menú que muntaràs, la llista de convidats que gestionaràs, i les quantitats que Entertain et calcula. També pots duplicar un esdeveniment sencer més endavant, ideal per a celebracions que repeteixes."),
            (8, 'Munta el menú', None, 'green',
             "Amb l'esdeveniment creat, omple'n el menú amb plats i begudes del teu catàleg, o crea'n de nous sobre la marxa sense perdre el fil. Entertain ajusta cada quantitat automàticament al nombre de comensals que has indicat, així el menú sempre és correcte per a la teva colla —i pots afinar les racions de cada plat només per a aquell esdeveniment. Els plats apareixen sempre en el seu ordre natural —aperitius, entrants, principals, postres i begudes— així el menú es llegeix net arreu."),
            (9, 'Convidats i invitacions', None, 'orange',
             "Porta la llista de convidats de cada esdeveniment des de la pestanya Convidats, afegint-los a mà o directament des dels contactes del telèfon. Marca l'estat de cadascú —pendent, confirmat o excusat— amb un color clar de semàfor, i un avís si confirmes més gent de la prevista. Envia les invitacions pel teu canal de sempre: WhatsApp, SMS o correu. Cada invitació pot portar un enllaç personal, perquè els convidats confirmin o declinin ells mateixos des d'una pàgina web mínima —i fins i tot indiquin les seves restriccions— directament a la teva llista."),
            (10, 'La compra', None, 'green',
             "L'últim pas ja el tens resolt. A partir del menú, Entertain genera la llista de la compra agrupada per proveïdor, amb cada quantitat ja calculada per al teu nombre de comensals —no has de sumar res a mà. Funciona en dos modes sobre la mateixa llista: Comandes, on prepares un missatge de comanda a punt d'enviar a cada proveïdor pel teu canal habitual; i En persona, una llista simple que vas marcant a mesura que poses coses al carret. El rebost guarda el que ja tens a casa."),
            (11, 'El full resum', None, 'orange',
             "Des de qualsevol esdeveniment pots generar un full resum: un PDF autocontingut que recull tot l'esdeveniment en un sol lloc. Reuneix les dades de l'esdeveniment, la llista de convidats, el menú sencer amb cada recepta i ingredient, les begudes, i la llista de la compra agrupada per proveïdor —tot amb fotos i l'aspecte d'Entertain. És ideal per imprimir-lo i tenir-lo a la cuina mentre cuines, o per compartir-lo amb qui t'ajuda a organitzar. El fitxer fins i tot pren el nom del teu esdeveniment, a punt per desar o enviar."),
        ],
        'footer': "Vols tots els detalls? Consulta el Manual d'usuari complet.   A cada pantalla trobaràs la icona ? amb explicacions.   Tens un suggeriment? Fes-nos-el arribar des de Configuració › Suggeriments.   Fotos d'stock proporcionades per Pexels.",
    },
    'es': {
        'doc_title': 'Guía de primeros pasos',
        'intro': 'Con Entertain organizas comidas y reuniones en casa, de la idea a la mesa. Primero preparas tu catálogo de platos, bebidas e ingredientes; después montas el menú de cada evento, invitas a la gente y obtienes la lista de la compra ya calculada y agrupada por proveedor. Todo lo que creas se reutiliza, así que cuanto más usas la app, más rápido te va. Empieza por el catálogo: es la base de todo.',
        'sections': [
            (1, 'El catálogo — la base', None, 'green',
             'Tu despensa reutilizable, y el corazón de Entertain. Aquí creas platos (cocinados en casa o comprados hechos), bebidas, ingredientes y tus proveedores —carnicería, pescadería, frutería, panadería. Lo preparas todo una vez y lo reutilizas en todos los eventos, en lugar de empezar de cero cada vez. Marca cada ingrediente como vegano, vegetariano o sin gluten, y los platos heredan la clasificación de sus ingredientes automáticamente, así siempre sabes quién puede comer qué.'),
            (2, 'Crea platos con IA', 'con IA', 'orange',
             'La manera más rápida de llenar el catálogo. Escribe un nombre o una breve descripción —incluso vaga— y el asistente te prepara una ficha completa: la lista de ingredientes con las cantidades, el número de raciones, la preparación paso a paso e incluso una foto. Lo revisas, ajustas lo que quieras y lo guardas. A partir de aquí el plato es tuyo, y lo editas como cualquier otro cuando te convenga. Cuando crea ingredientes nuevos, también te propone sus atributos dietéticos.'),
            (3, 'Crea un menú entero con IA', 'con IA', 'orange',
             'Cuando no sabes por dónde empezar un menú, deja que la IA te lo proponga entero. Responde unas preguntas rápidas sobre el evento —el tipo de comida, la formalidad, las necesidades dietéticas— y añade lo que quieras en texto libre. Obtienes una propuesta completa que mezcla platos que ya tienes en el catálogo, platos nuevos a medida, y bebidas para acompañar. La revisas con calma y eliges qué aceptas; completa el menú sin reemplazar nunca lo que ya tenías.'),
            (4, 'Fotos', 'Pexels', 'orange',
             'Una buena imagen hace que todo el catálogo entre por los ojos, y las fotos también aparecen en el menú y en la hoja resumen. Ponlas a tus platos, bebidas e ingredientes de tres maneras: hazla al momento con la cámara, elige una de la galería del teléfono, o busca en Pexels —un banco de fotos profesionales y gratuitas— sin salir de la app. La búsqueda rellena el nombre en tu idioma y en inglés a la vez, así encuentras más y mejores resultados cada vez.'),
            (5, 'El catálogo en tu idioma', None, 'green',
             'Entertain habla catalán, castellano e inglés, todos a la vez. Cuando escribes el nombre de un plato, una bebida o un ingrediente en tu idioma, la app rellena los otros dos automáticamente, así no escribes nunca lo mismo tres veces. Después, cada persona ve todo el catálogo en el idioma que tiene configurado en el teléfono. Es especialmente práctico si compartes la organización con alguien que habla otra lengua, o si cocinas para invitados internacionales.'),
            (6, 'Filtra el catálogo', None, 'green',
             'A medida que el catálogo crece, los filtros te ayudan a encontrar exactamente lo que buscas en un momento. Filtra los platos por sus atributos dietéticos —vegano, vegetariano o sin gluten, que se combinan— o por si son cocinados en casa o comprados hechos. Así puedes montar un menú teniendo presentes las necesidades concretas de tus invitados, o localizar rápido aquel plato comprado que te encantó y quieres volver a encargar. Los platos con clasificación desconocida no salen en los filtros positivos, para no dar falsas garantías.'),
            (7, 'Crea un evento', None, 'green',
             'Un evento es cualquier comida o reunión —una cena de cumpleaños, un almuerzo de Navidad, una barbacoa en el jardín. Ponle un nombre, una fecha y hora, un lugar, el número de personas que vendrán, y el formato de raciones: un plato individual por cabeza, o platos para compartir. Estos detalles son la base sobre la que se construye todo lo demás: el menú que montarás, la lista de invitados que gestionarás, y las cantidades que Entertain te calcula. También puedes duplicar un evento entero más adelante, ideal para celebraciones que repites.'),
            (8, 'Monta el menú', None, 'green',
             'Con el evento creado, llena su menú con platos y bebidas de tu catálogo, o crea nuevos sobre la marcha sin perder el hilo. Entertain ajusta cada cantidad automáticamente al número de comensales que has indicado, así el menú siempre es correcto para tu grupo —y puedes afinar las raciones de cada plato solo para ese evento. Los platos aparecen siempre en su orden natural —aperitivos, entrantes, principales, postres y bebidas— así el menú se lee limpio en todas partes.'),
            (9, 'Invitados e invitaciones', None, 'orange',
             'Lleva la lista de invitados de cada evento desde la pestaña Invitados, añadiéndolos a mano o directamente desde los contactos del teléfono. Marca el estado de cada uno —pendiente, confirmado o excusado— con un color claro de semáforo, y un aviso si confirmas más gente de la prevista. Envía las invitaciones por tu canal de siempre: WhatsApp, SMS o correo. Cada invitación puede llevar un enlace personal, para que los invitados confirmen o declinen ellos mismos desde una página web mínima —e incluso indiquen sus restricciones— directamente en tu lista.'),
            (10, 'La compra', None, 'green',
             'El último paso ya lo tienes resuelto. A partir del menú, Entertain genera la lista de la compra agrupada por proveedor, con cada cantidad ya calculada para tu número de comensales —no tienes que sumar nada a mano. Funciona en dos modos sobre la misma lista: Pedidos, donde preparas un mensaje de pedido listo para enviar a cada proveedor por tu canal habitual; y En persona, una lista simple que vas marcando a medida que pones cosas en el carrito. La despensa guarda lo que ya tienes en casa.'),
            (11, 'La hoja resumen', None, 'orange',
             'Desde cualquier evento puedes generar una hoja resumen: un PDF autocontenido que recoge todo el evento en un solo lugar. Reúne los datos del evento, la lista de invitados, el menú entero con cada receta e ingrediente, las bebidas, y la lista de la compra agrupada por proveedor —todo con fotos y el aspecto de Entertain. Es ideal para imprimirlo y tenerlo en la cocina mientras cocinas, o para compartirlo con quien te ayuda a organizar. El archivo incluso toma el nombre de tu evento, listo para guardar o enviar.'),
        ],
        'footer': '¿Quieres todos los detalles? Consulta el Manual de usuario completo.   En cada pantalla encontrarás el icono ? con explicaciones.   ¿Tienes una sugerencia? Háznosla llegar desde Configuración › Sugerencias.   Fotos de stock proporcionadas por Pexels.',
    },
}
