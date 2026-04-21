const Map<String, List<String>> kCitiesByCountry = {
  'Greece': [
    'Athens', 'Thessaloniki', 'Patras', 'Heraklion', 'Larissa', 'Volos',
    'Rhodes', 'Ioannina', 'Chania', 'Kavala', 'Piraeus', 'Kalamata',
    'Serres', 'Alexandroupoli', 'Xanthi', 'Katerini', 'Trikala', 'Chalcis',
    'Corfu', 'Mytilene', 'Agrinio', 'Drama', 'Veria', 'Lamia', 'Kozani',
    'Keratsini', 'Nikaia', 'Kallithea', 'Glyfada', 'Maroussi', 'Peristeri',
    'Ilion', 'Acharnai', 'Nea Smyrni', 'Chalandri', 'Kifissia', 'Palaio Faliro',
    'Galatsi', 'Zografou', 'Ilioupoli', 'Vyronas', 'Alimos', 'Korydallos',
    'Agios Dimitrios', 'Nea Ionia', 'Heraklion Attikis', 'Kos', 'Mykonos',
    'Santorini', 'Chios', 'Samos', 'Lefkada', 'Zakynthos', 'Kefalonia',
    'Sparti', 'Tripoli', 'Florina', 'Kastoria', 'Edessa', 'Kilkis',
    'Ptolemaida', 'Naousa', 'Preveza', 'Arta', 'Igoumenitsa', 'Thiva',
    'Livadia', 'Amfissa', 'Karditsa', 'Nafplio', 'Argos', 'Pyrgos',
    'Patra', 'Aigio', 'Korinthos', 'Megara', 'Eleusis', 'Perama',
  ],

  'Germany': [
    'Berlin', 'Munich', 'Hamburg', 'Cologne', 'Frankfurt', 'Stuttgart',
    'Düsseldorf', 'Dortmund', 'Essen', 'Leipzig', 'Dresden', 'Nuremberg',
    'Hanover', 'Bremen', 'Duisburg', 'Bochum', 'Wuppertal', 'Bielefeld',
    'Bonn', 'Münster', 'Karlsruhe', 'Mannheim', 'Augsburg', 'Wiesbaden',
    'Gelsenkirchen', 'Mönchengladbach', 'Braunschweig', 'Kiel', 'Freiburg',
    'Erfurt', 'Mainz', 'Lübeck', 'Rostock', 'Kassel', 'Halle',
    'Magdeburg', 'Saarbrücken', 'Krefeld', 'Oberhausen', 'Hamm',
    'Hagen', 'Potsdam', 'Ludwigshafen', 'Oldenburg', 'Osnabrück',
    'Leverkusen', 'Solingen', 'Heidelberg', 'Darmstadt', 'Regensburg',
    'Göttingen', 'Wolfsburg', 'Recklinghausen', 'Paderborn', 'Ingolstadt',
    'Heilbronn', 'Ulm', 'Würzburg', 'Pforzheim', 'Offenbach', 'Aachen',
    'Trier', 'Jena', 'Cottbus', 'Koblenz', 'Schwerin', 'Gera',
  ],

  'United Kingdom': [
    'London', 'Birmingham', 'Manchester', 'Leeds', 'Glasgow', 'Sheffield',
    'Bradford', 'Edinburgh', 'Liverpool', 'Bristol', 'Cardiff', 'Nottingham',
    'Leicester', 'Newcastle', 'Belfast', 'Coventry', 'Sunderland', 'Oxford',
    'Cambridge', 'Plymouth', 'Southampton', 'Portsmouth', 'Brighton',
    'Aberdeen', 'Dundee', 'Derby', 'Wolverhampton', 'Stoke-on-Trent',
    'Reading', 'Milton Keynes', 'Luton', 'Norwich', 'Swansea', 'Exeter',
    'York', 'Gloucester', 'Ipswich', 'Peterborough', 'Lincoln', 'Chester',
    'Cheltenham', 'Bath', 'Worcester', 'Hereford', 'Shrewsbury', 'Inverness',
    'Stirling', 'Perth', 'Paisley', 'Northampton', 'Blackpool', 'Bolton',
    'Middlesbrough', 'Huddersfield', 'Warrington', 'Slough', 'Crawley',
    'Southend-on-Sea', 'Colchester', 'Basildon', 'Burnley', 'Preston',
    'Blackburn', 'Stockport', 'Rochdale', 'Oldham', 'Salford',
  ],

  'United States': [
    'New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix', 'Philadelphia',
    'San Antonio', 'San Diego', 'Dallas', 'San Jose', 'Austin', 'Jacksonville',
    'Fort Worth', 'Columbus', 'Charlotte', 'Indianapolis', 'San Francisco',
    'Seattle', 'Denver', 'Boston', 'Nashville', 'Baltimore', 'Miami',
    'Atlanta', 'Minneapolis', 'Portland', 'Las Vegas', 'Memphis',
    'Louisville', 'Milwaukee', 'Albuquerque', 'Tucson', 'Fresno',
    'Sacramento', 'Kansas City', 'Mesa', 'Virginia Beach', 'Raleigh',
    'Omaha', 'Cleveland', 'Tampa', 'New Orleans', 'Detroit',
    'Orlando', 'Pittsburgh', 'Cincinnati', 'Anchorage', 'Lexington',
    'Saint Paul', 'St. Louis', 'Corpus Christi', 'Riverside', 'Newark',
    'Bakersfield', 'Plano', 'Aurora', 'Santa Ana', 'Anaheim', 'Stockton',
    'Greensboro', 'Henderson', 'Lincoln', 'Buffalo', 'Fort Wayne',
    'Jersey City', 'Chula Vista', 'Madison', 'Laredo', 'Lubbock',
    'Durham', 'Garland', 'Winston-Salem', 'Scottsdale', 'Baton Rouge',
    'Chandler', 'Gilbert', 'Reno', 'Irvine', 'Norfolk',
    'Spokane', 'Fremont', 'Glendale', 'San Bernardino', 'Birmingham',
    'Rochester', 'Richmond', 'Modesto', 'Des Moines', 'Salt Lake City',
    'Fayetteville', 'Tacoma', 'Huntsville', 'Grand Rapids', 'Columbus GA',
    'Knoxville', 'Worcester', 'Akron', 'Little Rock', 'Augusta',
  ],

  'France': [
    'Paris', 'Marseille', 'Lyon', 'Toulouse', 'Nice', 'Nantes', 'Strasbourg',
    'Montpellier', 'Bordeaux', 'Lille', 'Rennes', 'Toulon', 'Grenoble',
    'Dijon', 'Nîmes', 'Aix-en-Provence', 'Saint-Étienne', 'Reims',
    'Angers', 'Brest', 'Le Havre', 'Clermont-Ferrand', 'Villeurbanne',
    'Amiens', 'Limoges', 'Tours', 'Metz', 'Orléans', 'Besançon',
    'Caen', 'Mulhouse', 'Perpignan', 'Nancy', 'Rouen', 'Dunkirk',
    'Avignon', 'Poitiers', 'Fort-de-France', 'Nanterre', 'Versailles',
    'Créteil', 'Pau', 'Antony', 'Rueil-Malmaison', 'Saint-Denis',
    'Colombes', 'Montreuil', 'Boulogne-Billancourt', 'Calais', 'Argenteuil',
  ],

  'Italy': [
    'Rome', 'Milan', 'Naples', 'Turin', 'Palermo', 'Genoa', 'Bologna',
    'Florence', 'Bari', 'Catania', 'Venice', 'Verona', 'Messina',
    'Padua', 'Trieste', 'Brescia', 'Taranto', 'Prato', 'Modena',
    'Reggio Calabria', 'Reggio Emilia', 'Perugia', 'Ravenna', 'Livorno',
    'Cagliari', 'Foggia', 'Rimini', 'Salerno', 'Ferrara', 'Sassari',
    'Latina', 'Giugliano in Campania', 'Monza', 'Siracusa', 'Pescara',
    'Bergamo', 'Forlì', 'Trento', 'Vicenza', 'Terni', 'Bolzano',
    'Novara', 'Piacenza', 'Ancona', 'Andria', 'Udine', 'Arezzo',
    'Cesena', 'Lecce', 'Parma',
  ],

  'Spain': [
    'Madrid', 'Barcelona', 'Valencia', 'Seville', 'Zaragoza', 'Málaga',
    'Murcia', 'Palma', 'Las Palmas', 'Bilbao', 'Alicante', 'Córdoba',
    'Valladolid', 'Vigo', 'Gijón', 'Hospitalet', 'Granada', 'Vitoria',
    'Elche', 'Santa Cruz de Tenerife', 'Oviedo', 'Badalona', 'Cartagena',
    'Terrassa', 'Jerez de la Frontera', 'Sabadell', 'Móstoles', 'Santa Coloma',
    'Pamplona', 'Almería', 'Alcalá de Henares', 'Fuenlabrada', 'Leganés',
    'Getafe', 'San Sebastián', 'Burgos', 'Castellón', 'Albacete',
    'Santander', 'Logroño', 'Badajoz', 'Salamanca', 'Huelva', 'Lleida',
    'Mataró', 'Cádiz', 'León', 'Tarragona', 'Jaén',
  ],

  'Portugal': [
    'Lisbon', 'Porto', 'Braga', 'Coimbra', 'Setúbal', 'Funchal',
    'Aveiro', 'Viseu', 'Faro', 'Évora', 'Guimarães', 'Loures',
    'Amadora', 'Sintra', 'Cascais', 'Almada', 'Seixal', 'Oeiras',
    'Matosinhos', 'Vila Nova de Gaia', 'Odivelas', 'Gondomar', 'Barcelos',
    'Viana do Castelo', 'Portimão', 'Vila Real', 'Bragança', 'Leiria',
    'Santarém', 'Ponta Delgada',
  ],

  'Netherlands': [
    'Amsterdam', 'Rotterdam', 'The Hague', 'Utrecht', 'Eindhoven',
    'Groningen', 'Tilburg', 'Almere', 'Breda', 'Nijmegen', 'Haarlem',
    'Arnhem', 'Zaanstad', 'Enschede', 'Amersfoort', 'Apeldoorn',
    'Dordrecht', 'Leiden', 'Zwolle', 'Haarlemmermeer', 'Zoetermeer',
    'Maastricht', 'Westland', 'Emmen', 'Delft', 'Deventer', 'Sittard',
    'Helmond', 'Alkmaar', 'Venlo',
  ],

  'Belgium': [
    'Brussels', 'Antwerp', 'Ghent', 'Liège', 'Bruges', 'Namur',
    'Charleroi', 'Mechelen', 'Aalst', 'Hasselt', 'Sint-Niklaas', 'Kortrijk',
    'Ostend', 'Genk', 'Turnhout', 'Leuven', 'Mons', 'Roeselare',
    'Beveren', 'Mouscron',
  ],

  'Switzerland': [
    'Zurich', 'Geneva', 'Basel', 'Bern', 'Lausanne', 'Winterthur',
    'Lucerne', 'St. Gallen', 'Lugano', 'Biel', 'Thun', 'Köniz',
    'La Chaux-de-Fonds', 'Schaffhausen', 'Fribourg', 'Vernier', 'Chur',
    'Neuchâtel', 'Uster', 'Sion',
  ],

  'Austria': [
    'Vienna', 'Graz', 'Linz', 'Salzburg', 'Innsbruck', 'Klagenfurt',
    'Villach', 'Wels', 'Sankt Pölten', 'Dornbirn', 'Steyr', 'Wiener Neustadt',
    'Feldkirch', 'Bregenz', 'Leonding', 'Klosterneuburg', 'Baden', 'Leoben',
  ],

  'Sweden': [
    'Stockholm', 'Gothenburg', 'Malmö', 'Uppsala', 'Linköping',
    'Örebro', 'Västerås', 'Helsingborg', 'Norrköping', 'Umeå',
    'Jönköping', 'Lund', 'Borås', 'Huddinge', 'Sundsvall',
    'Gävle', 'Södertälje', 'Karlstad', 'Täby', 'Halmstad',
    'Botkyrka', 'Haninge', 'Nacka', 'Järfälla', 'Tyresö',
  ],

  'Norway': [
    'Oslo', 'Bergen', 'Trondheim', 'Stavanger', 'Drammen', 'Fredrikstad',
    'Kristiansand', 'Tromsø', 'Sandnes', 'Sarpsborg', 'Bodø', 'Ålesund',
    'Skien', 'Sandefjord', 'Haugesund', 'Moss', 'Arendal', 'Hamar',
    'Porsgrunn', 'Kongsberg',
  ],

  'Denmark': [
    'Copenhagen', 'Aarhus', 'Odense', 'Aalborg', 'Esbjerg', 'Randers',
    'Kolding', 'Horsens', 'Vejle', 'Roskilde', 'Helsingør', 'Silkeborg',
    'Næstved', 'Fredericia', 'Viborg', 'Frederiksberg',
  ],

  'Finland': [
    'Helsinki', 'Espoo', 'Tampere', 'Vantaa', 'Oulu', 'Turku', 'Jyväskylä',
    'Lahti', 'Kuopio', 'Kouvola', 'Pori', 'Joensuu', 'Lappeenranta',
    'Hämeenlinna', 'Vaasa', 'Rovaniemi', 'Seinäjoki',
  ],

  'Ireland': [
    'Dublin', 'Cork', 'Limerick', 'Galway', 'Waterford', 'Drogheda',
    'Dundalk', 'Swords', 'Bray', 'Navan', 'Kilkenny', 'Ennis',
    'Carlow', 'Tralee', 'Sligo',
  ],

  'Poland': [
    'Warsaw', 'Kraków', 'Łódź', 'Wrocław', 'Poznań', 'Gdańsk',
    'Szczecin', 'Katowice', 'Lublin', 'Bydgoszcz', 'Białystok', 'Rzeszów',
    'Gdynia', 'Częstochowa', 'Sosnowiec', 'Radom', 'Kielce', 'Gliwice',
    'Toruń', 'Bytom', 'Zabrze', 'Olsztyn', 'Bielsko-Biała', 'Ruda Śląska',
    'Rybnik', 'Tychy', 'Opole', 'Elbląg', 'Chorzów', 'Wałbrzych',
    'Płock', 'Włocławek', 'Tarnów', 'Zielona Góra', 'Legnica',
  ],

  'Czechia': [
    'Prague', 'Brno', 'Ostrava', 'Plzeň', 'Olomouc', 'Liberec',
    'České Budějovice', 'Hradec Králové', 'Ústí nad Labem', 'Pardubice',
    'Havirov', 'Zlín', 'Kladno', 'Most', 'Opava', 'Frýdek-Místek',
  ],

  'Slovakia': [
    'Bratislava', 'Košice', 'Prešov', 'Žilina', 'Nitra', 'Banská Bystrica',
    'Trnava', 'Martin', 'Trenčín',
  ],

  'Hungary': [
    'Budapest', 'Debrecen', 'Pécs', 'Miskolc', 'Győr', 'Szeged',
    'Nyíregyháza', 'Kecskemét', 'Székesfehérvár', 'Szombathely',
    'Szolnok', 'Tatabánya', 'Érd', 'Kaposvár', 'Veszprém',
  ],

  'Romania': [
    'Bucharest', 'Cluj-Napoca', 'Timișoara', 'Iași', 'Constanța',
    'Craiova', 'Brașov', 'Galați', 'Ploiești', 'Oradea',
    'Brăila', 'Arad', 'Pitești', 'Sibiu', 'Bacău', 'Târgu Mureș',
    'Baia Mare', 'Buzău', 'Botoșani', 'Satu Mare', 'Râmnicu Vâlcea',
    'Drobeta-Turnu Severin', 'Suceava', 'Piatra Neamț', 'Deva',
  ],

  'Bulgaria': [
    'Sofia', 'Plovdiv', 'Varna', 'Burgas', 'Ruse', 'Stara Zagora',
    'Pleven', 'Sliven', 'Dobrich', 'Shumen', 'Pernik', 'Haskovo',
    'Yambol', 'Pazardzhik', 'Blagoevgrad', 'Vratsa', 'Gabrovo', 'Vidin',
    'Montana', 'Targovishte',
  ],

  'Serbia': [
    'Belgrade', 'Novi Sad', 'Niš', 'Kragujevac', 'Subotica',
    'Zrenjanin', 'Pančevo', 'Čačak', 'Novi Pazar', 'Kruševac',
    'Smederevo', 'Valjevo', 'Šabac', 'Leskovac',
  ],

  'Croatia': [
    'Zagreb', 'Split', 'Rijeka', 'Osijek', 'Zadar', 'Pula',
    'Slavonski Brod', 'Karlovac', 'Varaždin', 'Šibenik', 'Sisak',
    'Dubrovnik', 'Bjelovar', 'Čakovec', 'Vukovar',
  ],

  'Slovenia': [
    'Ljubljana', 'Maribor', 'Celje', 'Kranj', 'Koper', 'Velenje',
    'Novo Mesto', 'Ptuj', 'Nova Gorica',
  ],

  'Bosnia & Herzegovina': [
    'Sarajevo', 'Banja Luka', 'Mostar', 'Tuzla', 'Zenica',
    'Bijeljina', 'Brčko', 'Prijedor', 'Doboj',
  ],

  'North Macedonia': [
    'Skopje', 'Bitola', 'Kumanovo', 'Tetovo', 'Ohrid', 'Gostivar',
    'Štip', 'Strumica',
  ],

  'Albania': [
    'Tirana', 'Durrës', 'Vlorë', 'Shkodër', 'Elbasan', 'Korçë',
    'Fier', 'Berat', 'Lushnjë', 'Gjirokastër', 'Kukës',
  ],

  'Turkey': [
    'Istanbul', 'Ankara', 'Izmir', 'Bursa', 'Antalya', 'Adana',
    'Konya', 'Mersin', 'Gaziantep', 'Kayseri', 'Diyarbakır', 'Eskişehir',
    'Samsun', 'Denizli', 'Trabzon', 'Malatya', 'Kocaeli', 'Erzurum',
    'Van', 'Manisa', 'Batman', 'Gebze', 'Şanlıurfa', 'Sakarya',
    'Hatay', 'Elazığ', 'Kahramanmaraş', 'Mardin', 'Balıkesir', 'Ordu',
    'Tekirdağ', 'Tarsus', 'Sivas', 'Karabük', 'Aksaray',
  ],

  'Cyprus': [
    'Nicosia', 'Limassol', 'Larnaca', 'Paphos', 'Famagusta',
    'Strovolos', 'Lakatamia', 'Engomi', 'Paralimni',
  ],

  'Ukraine': [
    'Kyiv', 'Kharkiv', 'Odesa', 'Dnipro', 'Zaporizhzhia', 'Lviv',
    'Kryvyi Rih', 'Mykolaiv', 'Mariupol', 'Vinnytsia', 'Kherson', 'Poltava',
    'Chernihiv', 'Cherkasy', 'Zhytomyr', 'Sumy', 'Rivne', 'Ivano-Frankivsk',
    'Ternopil', 'Khmelnytskyi', 'Uzhhorod', 'Lutsk', 'Chernivtsi',
  ],

  'Georgia': [
    'Tbilisi', 'Batumi', 'Kutaisi', 'Rustavi', 'Gori', 'Zugdidi',
    'Poti', 'Sokhumi',
  ],

  'Israel': [
    'Tel Aviv', 'Jerusalem', 'Haifa', 'Beer Sheva', 'Petah Tikva',
    'Ashdod', 'Netanya', 'Rishon LeZion', 'Holon', 'Bnei Brak',
    'Ramat Gan', 'Bat Yam', 'Rehovot', 'Herzliya', 'Kfar Saba',
    'Ra\'anana', 'Ashkelon', 'Nazareth', 'Lod', 'Ramla',
  ],

  'United Arab Emirates': [
    'Dubai', 'Abu Dhabi', 'Sharjah', 'Ajman', 'Ras Al Khaimah',
    'Fujairah', 'Umm Al Quwain', 'Al Ain', 'Khalifa City',
    'Al Quoz', 'Jebel Ali',
  ],

  'Saudi Arabia': [
    'Riyadh', 'Jeddah', 'Mecca', 'Medina', 'Dammam', 'Taif',
    'Khobar', 'Tabuk', 'Abha', 'Buraidah', 'Hofuf', 'Hail',
    'Najran', 'Jizan', 'Yanbu', 'Al Mubarraz', 'Khamis Mushait',
  ],

  'Qatar': [
    'Doha', 'Al Rayyan', 'Al Wakra', 'Al Khor', 'Umm Salal', 'Mesaieed',
  ],

  'Egypt': [
    'Cairo', 'Alexandria', 'Giza', 'Port Said', 'Suez', 'Luxor',
    'Aswan', 'Mansoura', 'Tanta', 'Ismailia', 'Assiut', 'Zagazig',
    'Faiyum', 'Sharm el-Sheikh', 'Hurghada', 'Minya', 'Damanhur',
    'Sohag', 'Qena', 'New Cairo',
  ],

  'Morocco': [
    'Casablanca', 'Rabat', 'Fez', 'Marrakesh', 'Tangier', 'Agadir',
    'Meknes', 'Oujda', 'Kenitra', 'Tetouan', 'Safi', 'El Jadida',
    'Beni Mellal', 'Nador', 'Mohammedia', 'Khouribga', 'Settat',
  ],

  'South Africa': [
    'Johannesburg', 'Cape Town', 'Durban', 'Pretoria', 'Port Elizabeth',
    'Bloemfontein', 'East London', 'Polokwane', 'Nelspruit',
    'Kimberley', 'Rustenburg', 'Pietermaritzburg', 'Vereeniging',
    'George', 'Richards Bay', 'Soweto', 'Tembisa',
  ],

  'India': [
    'Mumbai', 'Delhi', 'Bangalore', 'Hyderabad', 'Ahmedabad', 'Chennai',
    'Kolkata', 'Surat', 'Pune', 'Jaipur', 'Lucknow', 'Kanpur',
    'Nagpur', 'Indore', 'Bhopal', 'Visakhapatnam', 'Patna', 'Vadodara',
    'Ghaziabad', 'Ludhiana', 'Agra', 'Nashik', 'Faridabad', 'Meerut',
    'Rajkot', 'Varanasi', 'Srinagar', 'Aurangabad', 'Dhanbad',
    'Amritsar', 'Allahabad', 'Ranchi', 'Howrah', 'Coimbatore',
    'Jabalpur', 'Gwalior', 'Vijayawada', 'Jodhpur', 'Madurai',
    'Raipur', 'Kota', 'Chandigarh', 'Guwahati', 'Solapur',
    'Hubballi', 'Tiruchirappalli', 'Bareilly', 'Aligarh', 'Mysuru',
    'Gurgaon', 'Noida', 'Navi Mumbai', 'Thiruvananthapuram', 'Kochi',
  ],

  'China': [
    'Shanghai', 'Beijing', 'Guangzhou', 'Shenzhen', 'Tianjin',
    'Chongqing', 'Chengdu', 'Nanjing', 'Wuhan', 'Xi\'an', 'Hangzhou',
    'Shenyang', 'Harbin', 'Jinan', 'Qingdao', 'Zhengzhou', 'Dalian',
    'Changchun', 'Kunming', 'Nanchang', 'Changsha', 'Hefei', 'Fuzhou',
    'Taiyuan', 'Guiyang', 'Ürümqi', 'Shijiazhuang', 'Lanzhou',
    'Nanning', 'Xiamen', 'Ningbo', 'Dongguan', 'Foshan', 'Zhuhai',
    'Wenzhou', 'Suzhou', 'Wuxi', 'Nantong', 'Changzhou', 'Zhongshan',
    'Huizhou', 'Jiangmen', 'Zhanjiang', 'Shantou', 'Baotou',
    'Tangshan', 'Linyi', 'Jilin', 'Luoyang', 'Xuzhou',
  ],

  'Japan': [
    'Tokyo', 'Osaka', 'Nagoya', 'Sapporo', 'Fukuoka', 'Kobe', 'Kyoto',
    'Kawasaki', 'Yokohama', 'Hiroshima', 'Sendai', 'Kitakyushu',
    'Chiba', 'Setagaya', 'Niigata', 'Hamamatsu', 'Sagamihara',
    'Shizuoka', 'Okayama', 'Kumamoto', 'Kagoshima', 'Kanazawa',
    'Hachioji', 'Matsuyama', 'Higashiosaka', 'Nishinomiya', 'Urawa',
    'Funabashi', 'Matsudo', 'Ichikawa', 'Amagasaki', 'Naha',
  ],

  'South Korea': [
    'Seoul', 'Busan', 'Incheon', 'Daegu', 'Daejeon', 'Gwangju',
    'Suwon', 'Ulsan', 'Goyang', 'Seongnam', 'Bucheon', 'Ansan',
    'Anyang', 'Changwon', 'Cheongju', 'Jeonju', 'Cheonan', 'Namyangju',
    'Hwaseong', 'Gimhae', 'Pohang', 'Yongin',
  ],

  'Thailand': [
    'Bangkok', 'Chiang Mai', 'Pattaya', 'Phuket', 'Hat Yai',
    'Nonthaburi', 'Pak Kret', 'Udon Thani', 'Khon Kaen',
    'Nakhon Ratchasima', 'Surat Thani', 'Rayong', 'Chiang Rai',
    'Lampang', 'Nakhon Si Thammarat',
  ],

  'Vietnam': [
    'Ho Chi Minh City', 'Hanoi', 'Da Nang', 'Hai Phong', 'Can Tho',
    'Bien Hoa', 'Nha Trang', 'Hue', 'Vung Tau', 'Buon Ma Thuot',
    'Quy Nhon', 'Long Xuyen', 'Nam Dinh', 'Thai Nguyen', 'Rach Gia',
  ],

  'Philippines': [
    'Manila', 'Quezon City', 'Davao', 'Caloocan', 'Cebu City',
    'Zamboanga', 'Antipolo', 'Taguig', 'Pasig', 'Makati',
    'Cagayan de Oro', 'Parañaque', 'Bacolod', 'General Santos', 'Iloilo City',
    'Las Piñas', 'Valenzuela', 'Marikina',
  ],

  'Indonesia': [
    'Jakarta', 'Surabaya', 'Bandung', 'Medan', 'Bekasi', 'Tangerang',
    'Depok', 'Semarang', 'Makassar', 'Palembang', 'South Tangerang',
    'Denpasar', 'Batam', 'Pekanbaru', 'Yogyakarta', 'Bogor',
    'Bandar Lampung', 'Malang', 'Padang', 'Samarinda', 'Balikpapan',
    'Banjarmasin', 'Pontianak', 'Jambi', 'Manado',
  ],

  'Malaysia': [
    'Kuala Lumpur', 'George Town', 'Johor Bahru', 'Ipoh', 'Shah Alam',
    'Petaling Jaya', 'Kota Kinabalu', 'Kuching', 'Subang Jaya',
    'Klang', 'Seremban', 'Kota Bharu', 'Kuala Terengganu', 'Malacca City',
    'Alor Setar', 'Miri', 'Sandakan', 'Sibu',
  ],

  'Singapore': ['Singapore'],

  'Australia': [
    'Sydney', 'Melbourne', 'Brisbane', 'Perth', 'Adelaide', 'Gold Coast',
    'Newcastle', 'Canberra', 'Sunshine Coast', 'Wollongong', 'Geelong',
    'Hobart', 'Darwin', 'Cairns', 'Townsville', 'Toowoomba',
    'Ballarat', 'Bendigo', 'Launceston', 'Albury',
  ],

  'New Zealand': [
    'Auckland', 'Wellington', 'Christchurch', 'Hamilton', 'Tauranga',
    'Dunedin', 'Napier', 'Palmerston North', 'Nelson', 'Rotorua',
    'New Plymouth', 'Invercargill', 'Whangarei',
  ],

  'Canada': [
    'Toronto', 'Montreal', 'Vancouver', 'Calgary', 'Edmonton', 'Ottawa',
    'Winnipeg', 'Quebec City', 'Hamilton', 'Kitchener', 'London',
    'Halifax', 'Victoria', 'Oshawa', 'Windsor', 'Saskatoon', 'Regina',
    'St. John\'s', 'Kelowna', 'Abbotsford', 'Barrie', 'Sherbrooke',
    'Guelph', 'Kanata', 'Burnaby', 'Surrey', 'Laval', 'Mississauga',
    'Brampton', 'Markham',
  ],

  'Mexico': [
    'Mexico City', 'Guadalajara', 'Monterrey', 'Puebla', 'Tijuana',
    'León', 'Ciudad Juárez', 'Zapopan', 'Cancún', 'Mexicali',
    'Mérida', 'San Luis Potosí', 'Aguascalientes', 'Querétaro',
    'Hermosillo', 'Chihuahua', 'Saltillo', 'Morelia', 'Culiacán',
    'Toluca', 'Veracruz', 'Acapulco', 'Torreón', 'Tepic', 'Tuxtla Gutiérrez',
    'Oaxaca', 'Villahermosa', 'Mazatlán',
  ],

  'Brazil': [
    'São Paulo', 'Rio de Janeiro', 'Brasília', 'Salvador', 'Fortaleza',
    'Belo Horizonte', 'Manaus', 'Curitiba', 'Recife', 'Porto Alegre',
    'Belém', 'Goiânia', 'Guarulhos', 'Campinas', 'São Luís',
    'Maceió', 'Duque de Caxias', 'Natal', 'Campo Grande', 'Teresina',
    'São Bernardo do Campo', 'Nova Iguaçu', 'João Pessoa', 'Santo André',
    'Osasco', 'Contagem', 'Ribeirão Preto', 'Uberlândia', 'Aracaju',
    'Feira de Santana', 'Sorocaba', 'Niterói', 'Florianópolis',
    'Porto Velho', 'Cuiabá', 'Macapá', 'Boa Vista', 'Palmas',
  ],

  'Argentina': [
    'Buenos Aires', 'Córdoba', 'Rosario', 'Mendoza', 'La Plata',
    'Tucumán', 'Mar del Plata', 'Salta', 'Santa Fe', 'San Juan',
    'Resistencia', 'Santiago del Estero', 'Corrientes', 'Posadas',
    'Bahía Blanca', 'Neuquén', 'Paraná', 'Formosa', 'San Rafael',
    'Río Cuarto',
  ],

  'Chile': [
    'Santiago', 'Valparaíso', 'Concepción', 'Antofagasta', 'Viña del Mar',
    'Temuco', 'Rancagua', 'Talca', 'Arica', 'Iquique',
    'La Serena', 'Puerto Montt', 'Coquimbo', 'Calama', 'Osorno',
    'Valdivia', 'Chillán', 'Punta Arenas',
  ],
};

// Flat list for backwards compatibility
final List<String> kCities = kCitiesByCountry.values
    .expand((cities) => cities)
    .toSet()
    .toList()
  ..sort();
