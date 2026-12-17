/// Bibliothèque complète Hors-Ligne des 14 Régions, Départements et
/// principaux Villages / Communes rurales agropastorales du Sénégal,
/// avec leurs coordonnées GPS réelles (pour la cartographie de l'Observateur).

class LocaliteSenegal {
  final String village;
  final String departement;
  final String region;
  final double latitude;
  final double longitude;

  const LocaliteSenegal({
    required this.village,
    required this.departement,
    required this.region,
    required this.latitude,
    required this.longitude,
  });

  String get nomComplet => '$village, $departement, $region';
}

class RegionSenegal {
  final String nom;
  final String zonePastorale;
  final String emoji;
  final List<LocaliteSenegal> localites;

  const RegionSenegal({
    required this.nom,
    required this.zonePastorale,
    required this.emoji,
    required this.localites,
  });
}

class SenegalLocalites {
  static const List<RegionSenegal> regions = [
    // =========================================================
    // 1. RÉGION DE LOUGA (Cœur de la Zone Sylvo-Pastorale / Ferlo)
    // =========================================================
    RegionSenegal(
      nom: 'Louga',
      zonePastorale: 'Zone Sylvo-Pastorale (Ferlo)',
      emoji: '🐪🐄',
      localites: [
        LocaliteSenegal(village: 'Dahra Djoloff', departement: 'Linguère', region: 'Louga', latitude: 15.3484, longitude: -15.4799),
        LocaliteSenegal(village: 'Linguère', departement: 'Linguère', region: 'Louga', latitude: 15.3953, longitude: -15.1193),
        LocaliteSenegal(village: 'Barkédji', departement: 'Linguère', region: 'Louga', latitude: 15.2775, longitude: -14.8672),
        LocaliteSenegal(village: 'Dodji', departement: 'Linguère', region: 'Louga', latitude: 15.5411, longitude: -14.9547),
        LocaliteSenegal(village: 'Yang-Yang', departement: 'Linguère', region: 'Louga', latitude: 15.6558, longitude: -15.3514),
        LocaliteSenegal(village: 'Labgar', departement: 'Linguère', region: 'Louga', latitude: 15.8331, longitude: -14.8086),
        LocaliteSenegal(village: 'Ouarkhokh', departement: 'Linguère', region: 'Louga', latitude: 15.3833, longitude: -15.2333),
        LocaliteSenegal(village: 'Kamb', departement: 'Linguère', region: 'Louga', latitude: 15.5028, longitude: -15.5453),
        LocaliteSenegal(village: 'Mbeuleukhé', departement: 'Linguère', region: 'Louga', latitude: 15.6122, longitude: -15.4239),
        LocaliteSenegal(village: 'Boulal', departement: 'Linguère', region: 'Louga', latitude: 15.2917, longitude: -15.6500),
        LocaliteSenegal(village: 'Sagatta Djoloff', departement: 'Linguère', region: 'Louga', latitude: 15.2667, longitude: -15.5333),
        LocaliteSenegal(village: 'Deali', departement: 'Linguère', region: 'Louga', latitude: 15.1333, longitude: -15.3167),
        LocaliteSenegal(village: 'Thiamène Passe', departement: 'Linguère', region: 'Louga', latitude: 15.2500, longitude: -15.3667),
        LocaliteSenegal(village: 'Tessékéré Forage', departement: 'Linguère', region: 'Louga', latitude: 15.8542, longitude: -15.0583),
        LocaliteSenegal(village: 'Widou Thiengoly', departement: 'Linguère', region: 'Louga', latitude: 15.9869, longitude: -15.3081),
        LocaliteSenegal(village: 'Amaly', departement: 'Linguère', region: 'Louga', latitude: 15.7911, longitude: -15.1950),
        LocaliteSenegal(village: 'Gassane', departement: 'Linguère', region: 'Louga', latitude: 14.9667, longitude: -15.2000),
        LocaliteSenegal(village: 'Thiel', departement: 'Linguère', region: 'Louga', latitude: 14.9000, longitude: -15.0500),
        LocaliteSenegal(village: 'Coki', departement: 'Louga', region: 'Louga', latitude: 15.4956, longitude: -15.9869),
        LocaliteSenegal(village: 'Sakal', departement: 'Louga', region: 'Louga', latitude: 15.8333, longitude: -16.2333),
        LocaliteSenegal(village: 'Keur Momar Sarr', departement: 'Louga', region: 'Louga', latitude: 15.9219, longitude: -15.9683),
        LocaliteSenegal(village: 'Syer', departement: 'Louga', region: 'Louga', latitude: 15.9500, longitude: -15.8667),
        LocaliteSenegal(village: 'Ndiagne', departement: 'Louga', region: 'Louga', latitude: 15.6167, longitude: -15.9167),
        LocaliteSenegal(village: 'Guet Ardo', departement: 'Louga', region: 'Louga', latitude: 15.5833, longitude: -15.7333),
        LocaliteSenegal(village: 'Léona', departement: 'Louga', region: 'Louga', latitude: 15.7333, longitude: -16.3833),
        LocaliteSenegal(village: 'Kébémer', departement: 'Kébémer', region: 'Louga', latitude: 15.3689, longitude: -16.4425),
        LocaliteSenegal(village: 'Darou Mousty', departement: 'Kébémer', region: 'Louga', latitude: 15.0436, longitude: -16.0406),
        LocaliteSenegal(village: 'Ndande', departement: 'Kébémer', region: 'Louga', latitude: 15.2667, longitude: -16.5167),
        LocaliteSenegal(village: 'Sagatta Gueth', departement: 'Kébémer', region: 'Louga', latitude: 15.4167, longitude: -16.2167),
        LocaliteSenegal(village: 'Thiolom Fall', departement: 'Kébémer', region: 'Louga', latitude: 15.3167, longitude: -16.3000),
      ],
    ),

    // =========================================================
    // 2. RÉGION DE MATAM (Ferlo Est & Vallée du Fleuve)
    // =========================================================
    RegionSenegal(
      nom: 'Matam',
      zonePastorale: 'Ferlo Oriental & Dandé Mayo',
      emoji: '🐄🐑',
      localites: [
        LocaliteSenegal(village: 'Ranérou', departement: 'Ranérou-Ferlo', region: 'Matam', latitude: 15.2989, longitude: -13.9639),
        LocaliteSenegal(village: 'Vélingara Ferlo', departement: 'Ranérou-Ferlo', region: 'Matam', latitude: 15.0000, longitude: -14.6667),
        LocaliteSenegal(village: 'Lougré Thioly', departement: 'Ranérou-Ferlo', region: 'Matam', latitude: 15.4667, longitude: -14.4333),
        LocaliteSenegal(village: 'Oudalaye', departement: 'Ranérou-Ferlo', region: 'Matam', latitude: 15.1667, longitude: -13.7500),
        LocaliteSenegal(village: 'Yonoféré', departement: 'Ranérou-Ferlo', region: 'Matam', latitude: 15.2781, longitude: -14.4622),
        LocaliteSenegal(village: 'Fourdou', departement: 'Ranérou-Ferlo', region: 'Matam', latitude: 15.2167, longitude: -14.1167),
        LocaliteSenegal(village: 'Ourossogui', departement: 'Matam', region: 'Matam', latitude: 15.6056, longitude: -13.3211),
        LocaliteSenegal(village: 'Ogo', departement: 'Matam', region: 'Matam', latitude: 15.5500, longitude: -13.2833),
        LocaliteSenegal(village: 'Nabadji Civol', departement: 'Matam', region: 'Matam', latitude: 15.4667, longitude: -13.2500),
        LocaliteSenegal(village: 'Bokidiawé', departement: 'Matam', region: 'Matam', latitude: 15.4333, longitude: -13.2167),
        LocaliteSenegal(village: 'Agnam Civol', departement: 'Matam', region: 'Matam', latitude: 15.8667, longitude: -13.6833),
        LocaliteSenegal(village: 'Thilogne', departement: 'Matam', region: 'Matam', latitude: 15.9333, longitude: -13.6500),
        LocaliteSenegal(village: 'Kanel', departement: 'Kanel', region: 'Matam', latitude: 15.4917, longitude: -13.1764),
        LocaliteSenegal(village: 'Semmé', departement: 'Kanel', region: 'Matam', latitude: 15.1942, longitude: -12.9408),
        LocaliteSenegal(village: 'Ouro Sidy', departement: 'Kanel', region: 'Matam', latitude: 15.3833, longitude: -13.1000),
        LocaliteSenegal(village: 'Wourour', departement: 'Kanel', region: 'Matam', latitude: 15.1167, longitude: -13.0833),
        LocaliteSenegal(village: 'Bokiladji', departement: 'Kanel', region: 'Matam', latitude: 15.2667, longitude: -13.0167),
        LocaliteSenegal(village: 'Hamady Ounaré', departement: 'Kanel', region: 'Matam', latitude: 15.3358, longitude: -13.0156),
      ],
    ),

    // =========================================================
    // 3. RÉGION DE SAINT-LOUIS (Walo, Diéri & Vallée du Fleuve)
    // =========================================================
    RegionSenegal(
      nom: 'Saint-Louis',
      zonePastorale: 'Vallée du Fleuve (Walo & Diéri)',
      emoji: '🐄🌾',
      localites: [
        LocaliteSenegal(village: 'Podor', departement: 'Podor', region: 'Saint-Louis', latitude: 16.6522, longitude: -14.9589),
        LocaliteSenegal(village: 'Mboumba', departement: 'Podor', region: 'Saint-Louis', latitude: 16.2167, longitude: -14.1167),
        LocaliteSenegal(village: 'Galoya Toucouleur', departement: 'Podor', region: 'Saint-Louis', latitude: 16.0833, longitude: -13.8667),
        LocaliteSenegal(village: 'Pété', departement: 'Podor', region: 'Saint-Louis', latitude: 16.0667, longitude: -13.8167),
        LocaliteSenegal(village: 'Gamadji Saré', departement: 'Podor', region: 'Saint-Louis', latitude: 16.5333, longitude: -14.7000),
        LocaliteSenegal(village: 'Dodel', departement: 'Podor', region: 'Saint-Louis', latitude: 16.4833, longitude: -14.4333),
        LocaliteSenegal(village: 'Guédé Village', departement: 'Podor', region: 'Saint-Louis', latitude: 16.5333, longitude: -14.7833),
        LocaliteSenegal(village: 'Ndioum', departement: 'Podor', region: 'Saint-Louis', latitude: 16.5128, longitude: -14.6469),
        LocaliteSenegal(village: 'Aéré Lao', departement: 'Podor', region: 'Saint-Louis', latitude: 16.3833, longitude: -14.3167),
        LocaliteSenegal(village: 'Fanaye', departement: 'Podor', region: 'Saint-Louis', latitude: 16.5333, longitude: -15.2167),
        LocaliteSenegal(village: 'Boké Dialloubé', departement: 'Podor', region: 'Saint-Louis', latitude: 16.2833, longitude: -14.1500),
        LocaliteSenegal(village: 'Richard-Toll', departement: 'Dagana', region: 'Saint-Louis', latitude: 16.4625, longitude: -15.7008),
        LocaliteSenegal(village: 'Ross Béthio', departement: 'Dagana', region: 'Saint-Louis', latitude: 16.2719, longitude: -16.1369),
        LocaliteSenegal(village: 'Mbane', departement: 'Dagana', region: 'Saint-Louis', latitude: 16.2667, longitude: -15.8000),
        LocaliteSenegal(village: 'Gnith', departement: 'Dagana', region: 'Saint-Louis', latitude: 16.1833, longitude: -15.9667),
        LocaliteSenegal(village: 'Bokhol', departement: 'Dagana', region: 'Saint-Louis', latitude: 16.5167, longitude: -15.5167),
        LocaliteSenegal(village: 'Mpal', departement: 'Saint-Louis', region: 'Saint-Louis', latitude: 15.9167, longitude: -16.2500),
        LocaliteSenegal(village: 'Fass Ngom', departement: 'Saint-Louis', region: 'Saint-Louis', latitude: 15.9333, longitude: -16.3500),
        LocaliteSenegal(village: 'Gandon', departement: 'Saint-Louis', region: 'Saint-Louis', latitude: 15.9667, longitude: -16.4333),
      ],
    ),

    // =========================================================
    // 4. RÉGION DE TAMBACOUNDA (Sénégal Oriental & Boundou)
    // =========================================================
    RegionSenegal(
      nom: 'Tambacounda',
      zonePastorale: 'Sénégal Oriental & Boundou',
      emoji: '🐂🐐',
      localites: [
        LocaliteSenegal(village: 'Koumpentoum', departement: 'Koumpentoum', region: 'Tambacounda', latitude: 13.9833, longitude: -14.5667),
        LocaliteSenegal(village: 'Malème Niani', departement: 'Koumpentoum', region: 'Tambacounda', latitude: 13.9333, longitude: -14.2833),
        LocaliteSenegal(village: 'Payar', departement: 'Koumpentoum', region: 'Tambacounda', latitude: 14.3167, longitude: -14.6667),
        LocaliteSenegal(village: 'Kouthiaba Wolof', departement: 'Koumpentoum', region: 'Tambacounda', latitude: 14.1667, longitude: -14.5500),
        LocaliteSenegal(village: 'Bamba Thialène', departement: 'Koumpentoum', region: 'Tambacounda', latitude: 14.0833, longitude: -14.3667),
        LocaliteSenegal(village: 'Koussanar', departement: 'Tambacounda', region: 'Tambacounda', latitude: 13.8667, longitude: -14.0833),
        LocaliteSenegal(village: 'Makacolibantang', departement: 'Tambacounda', region: 'Tambacounda', latitude: 13.7167, longitude: -14.3000),
        LocaliteSenegal(village: 'Missirah', departement: 'Tambacounda', region: 'Tambacounda', latitude: 13.5167, longitude: -13.5167),
        LocaliteSenegal(village: 'Dialacoto', departement: 'Tambacounda', region: 'Tambacounda', latitude: 13.3167, longitude: -13.2833),
        LocaliteSenegal(village: 'Sinthiou Malème', departement: 'Tambacounda', region: 'Tambacounda', latitude: 13.8167, longitude: -13.9167),
        LocaliteSenegal(village: 'Goudiry', departement: 'Goudiry', region: 'Tambacounda', latitude: 14.1833, longitude: -12.7167),
        LocaliteSenegal(village: 'Kothiary', departement: 'Goudiry', region: 'Tambacounda', latitude: 13.8500, longitude: -13.4333),
        LocaliteSenegal(village: 'Bala', departement: 'Goudiry', region: 'Tambacounda', latitude: 14.0167, longitude: -13.1500),
        LocaliteSenegal(village: 'Bani Israël', departement: 'Goudiry', region: 'Tambacounda', latitude: 14.2833, longitude: -12.8833),
        LocaliteSenegal(village: 'Bakel', departement: 'Bakel', region: 'Tambacounda', latitude: 14.9017, longitude: -12.4583),
        LocaliteSenegal(village: 'Kidira', departement: 'Bakel', region: 'Tambacounda', latitude: 14.4553, longitude: -12.2133),
        LocaliteSenegal(village: 'Diawara', departement: 'Bakel', region: 'Tambacounda', latitude: 15.0211, longitude: -12.5433),
        LocaliteSenegal(village: 'Gabou', departement: 'Bakel', region: 'Tambacounda', latitude: 14.7333, longitude: -12.6000),
      ],
    ),

    // =========================================================
    // 5. RÉGION DE KAFFRINE (Ndock & Bassin Agropastoral)
    // =========================================================
    RegionSenegal(
      nom: 'Kaffrine',
      zonePastorale: 'Bassin Agropastoral Central',
      emoji: '🐑🐐',
      localites: [
        LocaliteSenegal(village: 'Koungheul', departement: 'Koungheul', region: 'Kaffrine', latitude: 13.9833, longitude: -14.8000),
        LocaliteSenegal(village: 'Maka Yop', departement: 'Koungheul', region: 'Kaffrine', latitude: 13.8667, longitude: -14.7333),
        LocaliteSenegal(village: 'Ida Mouride', departement: 'Koungheul', region: 'Kaffrine', latitude: 13.9000, longitude: -14.6833),
        LocaliteSenegal(village: 'Saly Escale', departement: 'Koungheul', region: 'Kaffrine', latitude: 14.1000, longitude: -14.7000),
        LocaliteSenegal(village: 'Ribot Escale', departement: 'Koungheul', region: 'Kaffrine', latitude: 14.3167, longitude: -14.8167),
        LocaliteSenegal(village: 'Lour Escale', departement: 'Koungheul', region: 'Kaffrine', latitude: 14.1833, longitude: -14.9333),
        LocaliteSenegal(village: 'Birkelane', departement: 'Birkelane', region: 'Kaffrine', latitude: 14.1333, longitude: -15.7500),
        LocaliteSenegal(village: 'Mabo', departement: 'Birkelane', region: 'Kaffrine', latitude: 14.2667, longitude: -15.8833),
        LocaliteSenegal(village: 'Keur Mboucki', departement: 'Birkelane', region: 'Kaffrine', latitude: 14.0500, longitude: -15.8333),
        LocaliteSenegal(village: 'Malem Hodar', departement: 'Malem Hodar', region: 'Kaffrine', latitude: 14.0833, longitude: -15.2833),
        LocaliteSenegal(village: 'Daru Minam II', departement: 'Malem Hodar', region: 'Kaffrine', latitude: 14.2333, longitude: -15.1667),
        LocaliteSenegal(village: 'Sagna', departement: 'Malem Hodar', region: 'Kaffrine', latitude: 14.0333, longitude: -15.3833),
        LocaliteSenegal(village: 'Nganda', departement: 'Kaffrine', region: 'Kaffrine', latitude: 13.8333, longitude: -15.4333),
        LocaliteSenegal(village: 'Katakel', departement: 'Kaffrine', region: 'Kaffrine', latitude: 13.9667, longitude: -15.5167),
        LocaliteSenegal(village: 'Gniby', departement: 'Kaffrine', region: 'Kaffrine', latitude: 14.1833, longitude: -15.4833),
      ],
    ),

    // =========================================================
    // 6. RÉGION DE KOLDA (Fouladou & Haute-Casamance)
    // =========================================================
    RegionSenegal(
      nom: 'Kolda',
      zonePastorale: 'Fouladou (Élevage Ndama)',
      emoji: '🐄🌿',
      localites: [
        LocaliteSenegal(village: 'Vélingara', departement: 'Vélingara', region: 'Kolda', latitude: 13.1500, longitude: -14.1167),
        LocaliteSenegal(village: 'Diaobé-Kabendou', departement: 'Vélingara', region: 'Kolda', latitude: 12.9167, longitude: -14.1667),
        LocaliteSenegal(village: 'Kounkané', departement: 'Vélingara', region: 'Kolda', latitude: 12.9333, longitude: -14.0833),
        LocaliteSenegal(village: 'Pakour', departement: 'Vélingara', region: 'Kolda', latitude: 12.7500, longitude: -14.0167),
        LocaliteSenegal(village: 'Linkéring', departement: 'Vélingara', region: 'Kolda', latitude: 13.1000, longitude: -13.7833),
        LocaliteSenegal(village: 'Saré Coly Sallé', departement: 'Vélingara', region: 'Kolda', latitude: 13.2500, longitude: -14.2333),
        LocaliteSenegal(village: 'Médina Yoro Foulah', departement: 'Médina Yoro Foulah', region: 'Kolda', latitude: 13.3167, longitude: -14.9167),
        LocaliteSenegal(village: 'Pata', departement: 'Médina Yoro Foulah', region: 'Kolda', latitude: 13.3500, longitude: -15.1000),
        LocaliteSenegal(village: 'Fafacourou', departement: 'Médina Yoro Foulah', region: 'Kolda', latitude: 13.1833, longitude: -14.8833),
        LocaliteSenegal(village: 'Ndorna', departement: 'Médina Yoro Foulah', region: 'Kolda', latitude: 13.1500, longitude: -15.0500),
        LocaliteSenegal(village: 'Dabo', departement: 'Kolda', region: 'Kolda', latitude: 12.8167, longitude: -14.4833),
        LocaliteSenegal(village: 'Saré Bidji', departement: 'Kolda', region: 'Kolda', latitude: 12.9000, longitude: -14.9833),
        LocaliteSenegal(village: 'Tankanto Escale', departement: 'Kolda', region: 'Kolda', latitude: 12.7000, longitude: -15.1167),
        LocaliteSenegal(village: 'Guiro Yéro Bocar', departement: 'Kolda', region: 'Kolda', latitude: 12.9500, longitude: -14.7167),
      ],
    ),

    // =========================================================
    // 7. RÉGION DE KAOLACK (Saloum)
    // =========================================================
    RegionSenegal(
      nom: 'Kaolack',
      zonePastorale: 'Bassin du Saloum',
      emoji: '🐑🐓',
      localites: [
        LocaliteSenegal(village: 'Nioro du Rip', departement: 'Nioro du Rip', region: 'Kaolack', latitude: 13.7500, longitude: -15.8000),
        LocaliteSenegal(village: 'Keur Madiabel', departement: 'Nioro du Rip', region: 'Kaolack', latitude: 13.8500, longitude: -16.0500),
        LocaliteSenegal(village: 'Paoskoto', departement: 'Nioro du Rip', region: 'Kaolack', latitude: 13.7833, longitude: -15.8167),
        LocaliteSenegal(village: 'Médina Sabakh', departement: 'Nioro du Rip', region: 'Kaolack', latitude: 13.6167, longitude: -15.5833),
        LocaliteSenegal(village: 'Wack Ngouna', departement: 'Nioro du Rip', region: 'Kaolack', latitude: 13.8667, longitude: -15.9667),
        LocaliteSenegal(village: 'Guinguinéo', departement: 'Guinguinéo', region: 'Kaolack', latitude: 14.2667, longitude: -15.9500),
        LocaliteSenegal(village: 'Mbadakhoune', departement: 'Guinguinéo', region: 'Kaolack', latitude: 14.2333, longitude: -16.0500),
        LocaliteSenegal(village: 'Ourour', departement: 'Guinguinéo', region: 'Kaolack', latitude: 14.3167, longitude: -16.1000),
        LocaliteSenegal(village: 'Ndoffane', departement: 'Kaolack', region: 'Kaolack', latitude: 13.9167, longitude: -15.9333),
        LocaliteSenegal(village: 'Gandiaye', departement: 'Kaolack', region: 'Kaolack', latitude: 14.2333, longitude: -16.2667),
        LocaliteSenegal(village: 'Sibassor', departement: 'Kaolack', region: 'Kaolack', latitude: 14.1833, longitude: -16.1667),
        LocaliteSenegal(village: 'Ndiedieng', departement: 'Kaolack', region: 'Kaolack', latitude: 14.0167, longitude: -16.1167),
      ],
    ),

    // =========================================================
    // 8. RÉGION DE FATICK (Sine-Saloum)
    // =========================================================
    RegionSenegal(
      nom: 'Fatick',
      zonePastorale: 'Terroir du Sine',
      emoji: '🐄🐑',
      localites: [
        LocaliteSenegal(village: 'Foundiougne', departement: 'Foundiougne', region: 'Fatick', latitude: 14.1333, longitude: -16.4667),
        LocaliteSenegal(village: 'Passy', departement: 'Foundiougne', region: 'Fatick', latitude: 13.9833, longitude: -16.2667),
        LocaliteSenegal(village: 'Sokone', departement: 'Foundiougne', region: 'Fatick', latitude: 13.8833, longitude: -16.3667),
        LocaliteSenegal(village: 'Toubacouta', departement: 'Foundiougne', region: 'Fatick', latitude: 13.7833, longitude: -16.4833),
        LocaliteSenegal(village: 'Djilor', departement: 'Foundiougne', region: 'Fatick', latitude: 14.0667, longitude: -16.3333),
        LocaliteSenegal(village: 'Gossas', departement: 'Gossas', region: 'Fatick', latitude: 14.4833, longitude: -16.0667),
        LocaliteSenegal(village: 'Colobane', departement: 'Gossas', region: 'Fatick', latitude: 14.6167, longitude: -15.7333),
        LocaliteSenegal(village: 'Ouadiour', departement: 'Gossas', region: 'Fatick', latitude: 14.5167, longitude: -15.9167),
        LocaliteSenegal(village: 'Niakhar', departement: 'Fatick', region: 'Fatick', latitude: 14.4833, longitude: -16.4000),
        LocaliteSenegal(village: 'Diofior', departement: 'Fatick', region: 'Fatick', latitude: 14.1833, longitude: -16.6667),
        LocaliteSenegal(village: 'Tattaguine', departement: 'Fatick', region: 'Fatick', latitude: 14.4333, longitude: -16.6000),
        LocaliteSenegal(village: 'Diakhao', departement: 'Fatick', region: 'Fatick', latitude: 14.4000, longitude: -16.3833),
      ],
    ),

    // =========================================================
    // 9. RÉGION DE DIOURBEL (Baol)
    // =========================================================
    RegionSenegal(
      nom: 'Diourbel',
      zonePastorale: 'Bassin du Baol',
      emoji: '🐑🐐',
      localites: [
        LocaliteSenegal(village: 'Touba Mosquée', departement: 'Mbacké', region: 'Diourbel', latitude: 14.8500, longitude: -15.8833),
        LocaliteSenegal(village: 'Mbacké', departement: 'Mbacké', region: 'Diourbel', latitude: 14.7903, longitude: -15.9083),
        LocaliteSenegal(village: 'Kael', departement: 'Mbacké', region: 'Diourbel', latitude: 14.7500, longitude: -15.7333),
        LocaliteSenegal(village: 'Missirah Baol', departement: 'Mbacké', region: 'Diourbel', latitude: 14.9500, longitude: -15.7833),
        LocaliteSenegal(village: 'Sadio', departement: 'Mbacké', region: 'Diourbel', latitude: 14.8667, longitude: -15.6167),
        LocaliteSenegal(village: 'Taïf', departement: 'Mbacké', region: 'Diourbel', latitude: 14.7833, longitude: -15.6833),
        LocaliteSenegal(village: 'Bambey', departement: 'Bambey', region: 'Diourbel', latitude: 14.7000, longitude: -16.4500),
        LocaliteSenegal(village: 'Baba Garage', departement: 'Bambey', region: 'Diourbel', latitude: 14.9333, longitude: -16.4333),
        LocaliteSenegal(village: 'Lambaye', departement: 'Bambey', region: 'Diourbel', latitude: 14.8000, longitude: -16.5167),
        LocaliteSenegal(village: 'Ngoye', departement: 'Bambey', region: 'Diourbel', latitude: 14.6333, longitude: -16.3833),
        LocaliteSenegal(village: 'Ndoulo', departement: 'Diourbel', region: 'Diourbel', latitude: 14.6167, longitude: -16.1667),
        LocaliteSenegal(village: 'Ngohe', departement: 'Diourbel', region: 'Diourbel', latitude: 14.5833, longitude: -16.2833),
      ],
    ),

    // =========================================================
    // 10. RÉGION DE THIÈS (Cayor & Niayes)
    // =========================================================
    RegionSenegal(
      nom: 'Thiès',
      zonePastorale: 'Cayor & Zone des Niayes',
      emoji: '🐓🐑',
      localites: [
        LocaliteSenegal(village: 'Tivaouane', departement: 'Tivaouane', region: 'Thiès', latitude: 14.9500, longitude: -16.8167),
        LocaliteSenegal(village: 'Mékhe', departement: 'Tivaouane', region: 'Thiès', latitude: 15.1167, longitude: -16.6333),
        LocaliteSenegal(village: 'Pire Goureye', departement: 'Tivaouane', region: 'Thiès', latitude: 15.0167, longitude: -16.7167),
        LocaliteSenegal(village: 'Mboro', departement: 'Tivaouane', region: 'Thiès', latitude: 15.1500, longitude: -16.8833),
        LocaliteSenegal(village: 'Notto Gouye Diama', departement: 'Tivaouane', region: 'Thiès', latitude: 15.0167, longitude: -16.9500),
        LocaliteSenegal(village: 'Khombole', departement: 'Thiès', region: 'Thiès', latitude: 14.7667, longitude: -16.7000),
        LocaliteSenegal(village: 'Pout', departement: 'Thiès', region: 'Thiès', latitude: 14.7667, longitude: -17.0667),
        LocaliteSenegal(village: 'Thiénaba', departement: 'Thiès', region: 'Thiès', latitude: 14.7667, longitude: -16.8000),
        LocaliteSenegal(village: 'Notto', departement: 'Thiès', region: 'Thiès', latitude: 14.6833, longitude: -16.8833),
        LocaliteSenegal(village: 'Mbour', departement: 'Mbour', region: 'Thiès', latitude: 14.4167, longitude: -16.9667),
        LocaliteSenegal(village: 'Joal-Fadiouth', departement: 'Mbour', region: 'Thiès', latitude: 14.1667, longitude: -16.8333),
        LocaliteSenegal(village: 'Nguékhokh', departement: 'Mbour', region: 'Thiès', latitude: 14.5167, longitude: -17.0000),
        LocaliteSenegal(village: 'Sandiara', departement: 'Mbour', region: 'Thiès', latitude: 14.4333, longitude: -16.7833),
        LocaliteSenegal(village: 'Fissel', departement: 'Mbour', region: 'Thiès', latitude: 14.5333, longitude: -16.6167),
      ],
    ),

    // =========================================================
    // 11. RÉGION DE SÉDHIOU (Moyenne-Casamance / Pakao)
    // =========================================================
    RegionSenegal(
      nom: 'Sédhiou',
      zonePastorale: 'Moyenne-Casamance (Pakao)',
      emoji: '🐄🐓',
      localites: [
        LocaliteSenegal(village: 'Goudomp', departement: 'Goudomp', region: 'Sédhiou', latitude: 12.5778, longitude: -15.8722),
        LocaliteSenegal(village: 'Samine', departement: 'Goudomp', region: 'Sédhiou', latitude: 12.6333, longitude: -15.6500),
        LocaliteSenegal(village: 'Tanaff', departement: 'Goudomp', region: 'Sédhiou', latitude: 12.6500, longitude: -15.3500),
        LocaliteSenegal(village: 'Bounkiling', departement: 'Bounkiling', region: 'Sédhiou', latitude: 13.0333, longitude: -15.7000),
        LocaliteSenegal(village: 'Madina Wandifa', departement: 'Bounkiling', region: 'Sédhiou', latitude: 12.8833, longitude: -15.7333),
        LocaliteSenegal(village: 'Boghal', departement: 'Bounkiling', region: 'Sédhiou', latitude: 13.1000, longitude: -15.8167),
        LocaliteSenegal(village: 'Marsassoum', departement: 'Sédhiou', region: 'Sédhiou', latitude: 12.8333, longitude: -15.9833),
        LocaliteSenegal(village: 'Diannah Malary', departement: 'Sédhiou', region: 'Sédhiou', latitude: 12.8000, longitude: -15.4833),
      ],
    ),

    // =========================================================
    // 12. RÉGION DE ZIGUINCHOR (Basse-Casamance)
    // =========================================================
    RegionSenegal(
      nom: 'Ziguinchor',
      zonePastorale: 'Basse-Casamance',
      emoji: '🐐🐓',
      localites: [
        LocaliteSenegal(village: 'Bignona', departement: 'Bignona', region: 'Ziguinchor', latitude: 12.8103, longitude: -16.2264),
        LocaliteSenegal(village: 'Thionck Essyl', departement: 'Bignona', region: 'Ziguinchor', latitude: 12.7833, longitude: -16.5167),
        LocaliteSenegal(village: 'Diouloulou', departement: 'Bignona', region: 'Ziguinchor', latitude: 13.0333, longitude: -16.6000),
        LocaliteSenegal(village: 'Sindian', departement: 'Bignona', region: 'Ziguinchor', latitude: 12.9500, longitude: -16.1833),
        LocaliteSenegal(village: 'Oussouye', departement: 'Oussouye', region: 'Ziguinchor', latitude: 12.4850, longitude: -16.5469),
        LocaliteSenegal(village: 'Cabrousse', departement: 'Oussouye', region: 'Ziguinchor', latitude: 12.3500, longitude: -16.7167),
        LocaliteSenegal(village: 'Niaguis', departement: 'Ziguinchor', region: 'Ziguinchor', latitude: 12.5667, longitude: -16.1500),
        LocaliteSenegal(village: 'Nyassia', departement: 'Ziguinchor', region: 'Ziguinchor', latitude: 12.4667, longitude: -16.3667),
      ],
    ),

    // =========================================================
    // 13. RÉGION DE KÉDOUGOU (Sud-Est)
    // =========================================================
    RegionSenegal(
      nom: 'Kédougou',
      zonePastorale: 'Sud-Est Pastoral',
      emoji: '🐂🌿',
      localites: [
        LocaliteSenegal(village: 'Saraya', departement: 'Saraya', region: 'Kédougou', latitude: 12.8333, longitude: -11.7500),
        LocaliteSenegal(village: 'Sabodala', departement: 'Saraya', region: 'Kédougou', latitude: 13.1833, longitude: -12.1167),
        LocaliteSenegal(village: 'Salémata', departement: 'Salémata', region: 'Kédougou', latitude: 12.6333, longitude: -12.8167),
        LocaliteSenegal(village: 'Dakatéli', departement: 'Salémata', region: 'Kédougou', latitude: 12.5333, longitude: -12.7167),
        LocaliteSenegal(village: 'Bandafassi', departement: 'Kédougou', region: 'Kédougou', latitude: 12.5333, longitude: -12.3167),
        LocaliteSenegal(village: 'Fongolimbi', departement: 'Kédougou', region: 'Kédougou', latitude: 12.4167, longitude: -12.0167),
      ],
    ),

    // =========================================================
    // 14. RÉGION DE DAKAR (Zone périurbaine & Niayes)
    // =========================================================
    RegionSenegal(
      nom: 'Dakar',
      zonePastorale: 'Élevage Périurbain (Niayes)',
      emoji: '🐑🐓',
      localites: [
        LocaliteSenegal(village: 'Sangalkam', departement: 'Rufisque', region: 'Dakar', latitude: 14.7814, longitude: -17.2278),
        LocaliteSenegal(village: 'Bambilor', departement: 'Rufisque', region: 'Dakar', latitude: 14.8031, longitude: -17.1856),
        LocaliteSenegal(village: 'Tivaouane Peulh-Niaga', departement: 'Rufisque', region: 'Dakar', latitude: 14.8192, longitude: -17.2725),
        LocaliteSenegal(village: 'Sébikotane', departement: 'Rufisque', region: 'Dakar', latitude: 14.7467, longitude: -17.1369),
        LocaliteSenegal(village: 'Diamniadio', departement: 'Rufisque', region: 'Dakar', latitude: 14.7167, longitude: -17.1833),
        LocaliteSenegal(village: 'Yène', departement: 'Rufisque', region: 'Dakar', latitude: 14.6333, longitude: -17.1667),
        LocaliteSenegal(village: 'Keur Massar', departement: 'Keur Massar', region: 'Dakar', latitude: 14.7833, longitude: -17.3167),
      ],
    ),
  ];

  /// Retourne la liste à plat de toutes les localités rurales du Sénégal
  static List<LocaliteSenegal> get toutesLesLocalites {
    return regions.expand((r) => r.localites).toList();
  }
}
