class IndiaGeoData {
  static const Map<String, String> stateToZoneMap = {
    // North Region
    'Delhi': 'North Region',
    'Haryana': 'North Region',
    'Punjab': 'North Region',
    'Rajasthan': 'North Region',
    'Uttar Pradesh': 'North Region',
    'Uttarakhand': 'North Region',
    'Himachal Pradesh': 'North Region',
    'Jammu and Kashmir': 'North Region',
    'Ladakh': 'North Region',
    'Chandigarh': 'North Region',

    // West Region
    'Maharashtra': 'West Region',
    'Gujarat': 'West Region',
    'Goa': 'West Region',
    'Dadra and Nagar Haveli and Daman and Diu': 'West Region',

    // South Region
    'Karnataka': 'South Region',
    'Tamil Nadu': 'South Region',
    'Telangana': 'South Region',
    'Andhra Pradesh': 'South Region',
    'Kerala': 'South Region',
    'Puducherry': 'South Region',
    'Lakshadweep': 'South Region',

    // East Region
    'West Bengal': 'East Region',
    'Odisha': 'East Region',
    'Bihar': 'East Region',
    'Jharkhand': 'East Region',
    'Assam': 'East Region',
    'Arunachal Pradesh': 'East Region',
    'Manipur': 'East Region',
    'Meghalaya': 'East Region',
    'Mizoram': 'East Region',
    'Nagaland': 'East Region',
    'Sikkim': 'East Region',
    'Tripura': 'East Region',
    'Andaman and Nicobar Islands': 'East Region',

    // Central Region
    'Madhya Pradesh': 'Central Region',
    'Chhattisgarh': 'Central Region',
  };

  static const Map<String, List<String>> statesAndDistricts = {
    'Andhra Pradesh': [
      'Alluri Sitharama Raju', 'Anakapalli', 'Ananthapuramu', 'Annamayya', 'Bapatla',
      'Chittoor', 'Dr. B.R. Ambedkar Konaseema', 'East Godavari', 'Eluru', 'Guntur',
      'Kakinada', 'Krishna', 'Kurnool', 'Nandyal', 'NTR (Vijayawada)', 'Palnadu',
      'Parvathipuram Manyam', 'Prakasam', 'Sri Potti Sriramulu Nellore', 'Sri Sathya Sai',
      'Srikakulam', 'Tirupati', 'Visakhapatnam', 'Vizianagaram', 'West Godavari', 'YSR Kadapa'
    ],
    'Arunachal Pradesh': [
      'Anjaw', 'Changlang', 'Dibang Valley', 'East Kameng', 'East Siang',
      'Kamle', 'Kra Daadi', 'Kurung Kumey', 'Leparada', 'Lohit', 'Longding',
      'Lower Dibang Valley', 'Lower Siang', 'Lower Subansiri', 'Namsai', 'Pakke Kessang',
      'Papum Pare (Itanagar)', 'Shi Yomi', 'Siang', 'Tawang', 'Tirap', 'Upper Siang',
      'Upper Subansiri', 'West Kameng', 'West Siang'
    ],
    'Assam': [
      'Baksa', 'Barpeta', 'Biswanath', 'Bongaigaon', 'Cachar', 'Charaideo',
      'Chirang', 'Darrang', 'Dhemaji', 'Dhubri', 'Dibrugarh', 'Dima Hasao',
      'Goalpara', 'Golaghat', 'Hailakandi', 'Hojai', 'Jorhat', 'Kamrup Metropolitan (Guwahati)',
      'Kamrup Rural', 'Karbi Anglong', 'Karimganj', 'Kokrajhar', 'Lakhimpur', 'Majuli',
      'Morigaon', 'Nagaon', 'Nalbari', 'Sivasagar', 'Sonitpur', 'South Salmara-Mankachar',
      'Tinsukia', 'Udalguri', 'West Karbi Anglong'
    ],
    'Bihar': [
      'Araria', 'Arwal', 'Aurangabad', 'Banka', 'Begusarai', 'Bhagalpur', 'Bhojpur',
      'Buxar', 'Darbhanga', 'East Champaran (Motihari)', 'Gaya', 'Gopalganj', 'Jamui',
      'Jehanabad', 'Kaimur (Bhabua)', 'Katihar', 'Khagaria', 'Kishanganj', 'Lakhisarai',
      'Madhepura', 'Madhubani', 'Munger', 'Muzaffarpur', 'Nalanda', 'Nawada',
      'Patna', 'Purnia', 'Rohtas', 'Saharsa', 'Samastipur', 'Saran', 'Sheikhpura',
      'Sheohar', 'Sitamarhi', 'Siwan', 'Supaul', 'Vaishali (Hajipur)', 'West Champaran'
    ],
    'Chhattisgarh': [
      'Balod', 'Baloda Bazar', 'Balrampur', 'Bastar', 'Bemetara', 'Bijapur',
      'Bilaspur', 'Dantewada', 'Dhamtari', 'Durg', 'Gariaband', 'Gaurela-Pendra-Marwahi',
      'Janjgir-Champa', 'Jashpur', 'Kabirdham', 'Kanker', 'Khairagarh-Chhuikhadan-Gandai',
      'Kondagaon', 'Korba', 'Koriya', 'Mahasamund', 'Manendragarh-Chirmiri-Bharatpur',
      'Mohla-Manpur-Ambagarh Chowki', 'Mungeli', 'Narayanpur', 'Raigarh', 'Raipur',
      'Rajnandgaon', 'Sarangarh-Bilaigarh', 'Sakti', 'Sukma', 'Surajpur', 'Surguja'
    ],
    'Goa': ['North Goa (Panaji)', 'South Goa (Margao)'],
    'Gujarat': [
      'Ahmedabad', 'Amreli', 'Anand', 'Aravalli', 'Banaskantha', 'Bharuch',
      'Bhavnagar', 'Botad', 'Chhota Udaipur', 'Dahod', 'Dang', 'Devbhoomi Dwarka',
      'Gandhinagar', 'Gir Somnath', 'Jamnagar', 'Junagadh', 'Kheda', 'Kutch',
      'Mahisagar', 'Mehsana', 'Morbi', 'Narmada', 'Navsari', 'Panchmahal',
      'Patan', 'Porbandar', 'Rajkot', 'Sabarkantha', 'Surat', 'Surendranagar',
      'Tapi', 'Vadodara', 'Valsad (Vapi)'
    ],
    'Haryana': [
      'Ambala', 'Bhiwani', 'Charkhi Dadri', 'Faridabad', 'Fatehabad', 'Gurugram (Gurgaon)',
      'Hisar', 'Jhajjar (Bahadurgarh)', 'Jind', 'Kaithal', 'Karnal', 'Kurukshetra',
      'Mahendragarh', 'Nuh', 'Palwal', 'Panchkula', 'Panipat', 'Rewari (Bawal)',
      'Rohtak', 'Sirsa', 'Sonipat (Kundli / Rai)', 'Yamunanagar'
    ],
    'Himachal Pradesh': [
      'Bilaspur', 'Chamba', 'Hamirpur', 'Kangra', 'Kinnaur', 'Kullu',
      'Lahaul and Spiti', 'Mandi', 'Shimla', 'Sirmaur', 'Solan (Baddi)', 'Una'
    ],
    'Jharkhand': [
      'Bokaro', 'Chatra', 'Deoghar', 'Dhanbad', 'Dumka', 'East Singhbhum (Jamshedpur)',
      'Garhwa', 'Giridih', 'Godda', 'Gumla', 'Hazaribagh', 'Jamtara', 'Khunti',
      'Koderma', 'Latehar', 'Lohardaga', 'Pakur', 'Palamu', 'Ramgarh', 'Ranchi',
      'Sahibganj', 'Seraikela Kharsawan', 'Simdega', 'West Singhbhum'
    ],
    'Karnataka': [
      'Bagalkot', 'Ballari (Bellary)', 'Belagavi (Belgaum)', 'Bengaluru Rural (Hoskote)',
      'Bengaluru Urban (Bangalore)', 'Bidar', 'Chamarajanagar', 'Chikkaballapur',
      'Chikkamagaluru', 'Chitradurga', 'Dakshina Kannada (Mangalore)', 'Davanagere',
      'Dharwad (Hubli)', 'Gadag', 'Hassan', 'Haveri', 'Kalaburagi (Gulbarga)', 'Kodagu',
      'Kolar', 'Koppal', 'Mandya', 'Mysuru (Mysore)', 'Raichur', 'Ramanagara (Bidadi)',
      'Shivamogga (Shimoga)', 'Tumakuru (Tumkur / Vasanthanarasapura)', 'Udupi',
      'Uttara Kannada', 'Vijayanagara', 'Vijayapura (Bijapur)', 'Yadgir'
    ],
    'Kerala': [
      'Alappuzha', 'Ernakulam (Kochi)', 'Idukki', 'Kannur', 'Kasaragod',
      'Kollam', 'Kottayam', 'Kozhikode (Calicut)', 'Malappuram', 'Palakkad',
      'Pathanamthitta', 'Thiruvananthapuram (Trivandrum)', 'Thrissur', 'Wayanad'
    ],
    'Madhya Pradesh': [
      'Agar Malwa', 'Alirajpur', 'Anuppur', 'Ashoknagar', 'Balaghat', 'Barwani',
      'Betul', 'Bhind', 'Bhopal', 'Burhanpur', 'Chhatarpur', 'Chhindwara', 'Damoh',
      'Datia', 'Dewas', 'Dhar (Pithampur)', 'Dindori', 'Guna', 'Gwalior', 'Harda',
      'Hoshangabad (Narmadapuram)', 'Indore', 'Jabalpur', 'Jhabua', 'Katni',
      'Khandwa', 'Khargone', 'Mandla', 'Mandsaur', 'Morena', 'Narsinghpur',
      'Neemuch', 'Niwari', 'Panna', 'Raisen (Mandideep)', 'Rajgarh', 'Ratlam',
      'Rewa', 'Sagar', 'Satna', 'Sehore', 'Seoni', 'Shahdol', 'Shajapur',
      'Sheopur', 'Shivpuri', 'Sidhi', 'Singrauli', 'Tikamgarh', 'Ujjain', 'Umaria', 'Vidisha'
    ],
    'Maharashtra': [
      'Ahmednagar', 'Akola', 'Amravati', 'Aurangabad (Chhatrapati Sambhajinagar)',
      'Beed', 'Bhandara', 'Buldhana', 'Chandrapur', 'Dhule', 'Gadchiroli',
      'Gondia', 'Hingoli', 'Jalgaon', 'Jalna', 'Kolhapur', 'Latur',
      'Mumbai City', 'Mumbai Suburban', 'Nagpur (MIHAN)', 'Nanded', 'Nandurbar',
      'Nashik', 'Osmanabad (Dharashiv)', 'Palghar (Boisar / Vasai)', 'Parbhani',
      'Pune (Chakan / Talegaon / Ranjangaon)', 'Raigad (Nhava Sheva / Panvel / Taloja)',
      'Ratnagiri', 'Sangli', 'Satara', 'Sindhudurg', 'Solapur',
      'Thane (Bhiwandi / Kalyan / Dombivli)', 'Wardha', 'Washim', 'Yavatmal'
    ],
    'Manipur': [
      'Bishnupur', 'Chandel', 'Churachandpur', 'Imphal East', 'Imphal West',
      'Jiribam', 'Kakching', 'Kamjong', 'Kangpokpi', 'Noney', 'Pherzawl',
      'Senapati', 'Tamenglong', 'Tengnoupal', 'Thoubal', 'Ukhrul'
    ],
    'Meghalaya': [
      'East Garo Hills', 'East Jaintia Hills', 'East Khasi Hills (Shillong)',
      'Eastern West Khasi Hills', 'North Garo Hills', 'Ri-Bhoi (Byrnihat)',
      'South Garo Hills', 'South West Garo Hills', 'South West Khasi Hills',
      'West Garo Hills', 'West Jaintia Hills', 'West Khasi Hills'
    ],
    'Mizoram': [
      'Aizawl', 'Champhai', 'Hnahthial', 'Khawzawl', 'Kolasib', 'Lawngtlai',
      'Lunglei', 'Mamit', 'Saitual', 'Serchhip', 'Siaha'
    ],
    'Nagaland': [
      'Chümoukedima', 'Dimapur', 'Kiphire', 'Kohima', 'Longleng', 'Mokokchung',
      'Mon', 'Niuland', 'Noklak', 'Peren', 'Phek', 'Shamator', 'Tseminyü', 'Tuensang',
      'Wokha', 'Zünheboto'
    ],
    'Odisha': [
      'Angul', 'Balangir', 'Balasore', 'Bargarh', 'Bhadrak', 'Boudh',
      'Cuttack (Choudwar)', 'Deogarh', 'Dhenkanal', 'Gajapati', 'Ganjam',
      'Jagatsinghpur (Paradeep)', 'Jajpur (Kalinganagar)', 'Jharsuguda',
      'Kalahandi', 'Kandhamal', 'Kendrapara', 'Kendujhar (Keonjhar)',
      'Khordha (Bhubaneswar)', 'Koraput', 'Malkangiri', 'Mayurbhanj',
      'Nabarangpur', 'Nayagarh', 'Nuapada', 'Puri', 'Rayagada', 'Sambalpur',
      'Subarnapur (Sonepur)', 'Sundargarh (Rourkela)'
    ],
    'Punjab': [
      'Amritsar', 'Barnala', 'Bathinda', 'Faridkot', 'Fatehgarh Sahib',
      'Fazilka', 'Ferozepur', 'Gurdaspur', 'Hoshiarpur', 'Jalandhar',
      'Kapurthala', 'Ludhiana', 'Malerkotla', 'Mansa', 'Moga',
      'Pathankot', 'Patiala', 'Rupnagar (Ropar)', 'Sahibzada Ajit Singh Nagar (Mohali)',
      'Sangrur', 'Shahid Bhagat Singh Nagar (Nawanshahr)', 'Sri Muktsar Sahib', 'Tarn Taran'
    ],
    'Rajasthan': [
      'Ajmer', 'Alwar (Bhiwadi / Neemrana)', 'Anupgarh', 'Balotra', 'Banswara',
      'Baran', 'Barmer', 'Beawar', 'Bharatpur', 'Bhilwara', 'Bikaner',
      'Bundi', 'Chittorgarh', 'Churu', 'Dausa', 'Deeg', 'Dholpur',
      'Didwana-Kuchaman', 'Dudu', 'Dungarpur', 'Ganganagar', 'Gangapur City',
      'Hanumangarh', 'Jaipur Central', 'Jaipur Rural', 'Jaisalmer', 'Jalore',
      'Jhalawar', 'Jhunjhunu', 'Jodhpur City', 'Jodhpur Rural', 'Karauli',
      'Kekri', 'Khairthal-Tijara', 'Kota', 'Kotputli-Behror', 'Nagaur',
      'Neem Ka Thana', 'Pali', 'Phalodi', 'Pratapgarh', 'Rajsamand',
      'Salumbar', 'Sanchore', 'Sawai Madhopur', 'Shahpura', 'Sikar',
      'Sirohi', 'Tonk', 'Udaipur'
    ],
    'Sikkim': ['Gangtok', 'Gyalshing', 'Pakyong', 'Namchi', 'Mangan', 'Soreng'],
    'Tamil Nadu': [
      'Ariyalur', 'Chengalpattu', 'Chennai', 'Coimbatore', 'Cuddalore',
      'Dharmapuri', 'Dindigul', 'Erode', 'Kallakurichi', 'Kanchipuram (Sriperumbudur / Oragadam)',
      'Kanyakumari', 'Karur', 'Krishnagiri (Hosur)', 'Madurai', 'Mayiladuthurai',
      'Nagapattinam', 'Namakkal', 'Nilgiris', 'Perambalur', 'Pudukkottai',
      'Ramanathapuram', 'Ranipet', 'Salem', 'Sivaganga', 'Tenkasi', 'Thanjavur',
      'Theni', 'Thoothukudi (Tuticorin)', 'Tiruchirappalli (Trichy)', 'Tirunelveli',
      'Tirupathur', 'Tiruppur', 'Tiruvallur', 'Tiruvannamalai', 'Tiruvarur',
      'Vellore', 'Viluppuram', 'Virudhunagar'
    ],
    'Telangana': [
      'Adilabad', 'Bhadradri Kothagudem', 'Hanumakonda', 'Hyderabad',
      'Jagtial', 'Jangaon', 'Jayashankar Bhupalpally', 'Jogulamba Gadwal',
      'Kamareddy', 'Karimnagar', 'Khammam', 'Kumuram Bheem Asifabad',
      'Mahabubabad', 'Mahabubnagar', 'Mancherial', 'Medak',
      'Medchal-Malkajgiri', 'Mulugu', 'Nagarkurnool', 'Nalgonda',
      'Narayanpet', 'Nirmal', 'Nizamabad', 'Peddapalli', 'Rajanna Sircilla',
      'Rangareddy (Shamshabad / Maheshwaram)', 'Sangareddy (Patancheru)',
      'Siddipet', 'Suryapet', 'Vikarabad', 'Wanaparthy', 'Warangal', 'Yadadri Bhuvanagiri'
    ],
    'Tripura': [
      'Dhalai', 'Gomati', 'Khowai', 'North Tripura', 'Sepahijala',
      'South Tripura', 'Unakoti', 'West Tripura (Agartala)'
    ],
    'Uttar Pradesh': [
      'Agra', 'Aligarh', 'Ambedkar Nagar', 'Amethi', 'Amroha', 'Auraiya',
      'Ayodhya', 'Azamgarh', 'Baghpat', 'Bahraich', 'Ballia', 'Balrampur',
      'Banda', 'Barabanki', 'Bareilly', 'Basti', 'Bhadohi', 'Bijnor',
      'Budaun', 'Bulandshahr', 'Chandauli', 'Chitrakoot', 'Deoria', 'Etah',
      'Etawah', 'Farrukhabad', 'Fatehpur', 'Firozabad', 'Gautam Buddha Nagar (Noida / Greater Noida)',
      'Ghaziabad', 'Ghazipur', 'Gonda', 'Gorakhpur', 'Hamirpur', 'Hapur',
      'Hardoi', 'Hathras', 'Jalaun', 'Jaunpur', 'Jhansi', 'Kannauj',
      'Kanpur Dehat', 'Kanpur Nagar', 'Kasganj', 'Kaushambi', 'Kheri (Lakhimpur)',
      'Kushinagar', 'Lalitpur', 'Lucknow', 'Maharajganj', 'Mahoba', 'Mainpuri',
      'Mathura', 'Mau', 'Meerut', 'Mirzapur', 'Moradabad', 'Muzaffarnagar',
      'Pilibhit', 'Pratapgarh', 'Prayagraj (Allahabad)', 'Raebareli', 'Rampur',
      'Saharanpur', 'Sambhal', 'Sant Kabir Nagar', 'Shahjahanpur', 'Shamli',
      'Shravasti', 'Siddharthnagar', 'Sitapur', 'Sonbhadra', 'Sultanpur',
      'Unnao', 'Varanasi'
    ],
    'Uttarakhand': [
      'Almora', 'Bageshwar', 'Chamoli', 'Champawat', 'Dehradun', 'Haridwar (Roorkee)',
      'Nainital', 'Pauri Garhwal', 'Pithoragarh', 'Rudraprayag', 'Tehri Garhwal',
      'Udham Singh Nagar (Pantnagar / Rudrapur)', 'Uttarkashi'
    ],
    'West Bengal': [
      'Alipurduar', 'Bankura', 'Birbhum', 'Cooch Behar', 'Dakshin Dinajpur',
      'Darjeeling (Siliguri)', 'Hooghly (Dankuni)', 'Howrah', 'Jalpaiguri',
      'Jhargram', 'Kalimpong', 'Kolkata', 'Malda', 'Murshidabad', 'Nadia',
      'North 24 Parganas', 'Paschim Bardhaman (Durgapur / Asansol)',
      'Paschim Medinipur', 'Purba Bardhaman', 'Purba Medinipur (Haldia)',
      'Purulia', 'South 24 Parganas', 'Uttar Dinajpur'
    ],
    // Union Territories
    'Delhi': [
      'Central Delhi', 'East Delhi', 'New Delhi', 'North Delhi', 'North East Delhi',
      'North West Delhi', 'Shahdara', 'South Delhi', 'South East Delhi',
      'South West Delhi', 'West Delhi'
    ],
    'Chandigarh': ['Chandigarh Urban', 'Chandigarh Industrial Area Phase 1 & 2'],
    'Jammu and Kashmir': [
      'Anantnag', 'Bandipora', 'Baramulla', 'Budgam', 'Doda', 'Ganderbal',
      'Jammu (Bari Brahmana)', 'Kathua', 'Kishtwar', 'Kulgam', 'Kupwara',
      'Poonch', 'Pulwama', 'Rajouri', 'Ramban', 'Reasi', 'Samba', 'Shopian',
      'Srinagar', 'Udhampur'
    ],
    'Ladakh': ['Leh', 'Kargil'],
    'Puducherry': ['Puducherry', 'Karaikal', 'Mahe', 'Yanam'],
    'Dadra and Nagar Haveli and Daman and Diu': ['Dadra & Nagar Haveli (Silvassa)', 'Daman', 'Diu'],
    'Andaman and Nicobar Islands': ['Nicobar', 'North and Middle Andaman', 'South Andaman (Port Blair)'],
    'Lakshadweep': ['Lakshadweep'],
  };

  static const List<String> allZones = [
    'North Region',
    'West Region',
    'South Region',
    'East Region',
    'Central Region',
  ];

  static List<String> get allStates {
    final list = statesAndDistricts.keys.toList();
    list.sort();
    return list;
  }

  static List<String> getDistrictsForState(String state) {
    return statesAndDistricts[state] ?? ['Central District'];
  }

  static String getZoneForState(String state) {
    return stateToZoneMap[state] ?? 'North Region';
  }

  static String toDisplayZone(String? zone) {
    if (zone == null || zone.isEmpty || zone == 'ALL') return 'All Zones';
    final z = zone.trim().toLowerCase();
    if (z.contains('north') || z == 'nrw') return 'North Region';
    if (z.contains('west') || z == 'wrw') return 'West Region';
    if (z.contains('south') || z == 'srw') return 'South Region';
    if (z.contains('east') || z == 'erw') return 'East Region';
    if (z.contains('central') || z == 'crw') return 'Central Region';
    return zone;
  }

  static String toDbZone(String? zone) {
    if (zone == null || zone.isEmpty || zone == 'ALL') return 'ALL';
    final z = zone.trim().toLowerCase();
    if (z.contains('north') || z == 'nrw') return 'NRW';
    if (z.contains('west') || z == 'wrw') return 'WRW';
    if (z.contains('south') || z == 'srw') return 'SRW';
    if (z.contains('east') || z == 'erw') return 'ERW';
    if (z.contains('central') || z == 'crw') return 'CRW';
    return zone;
  }
}
