class ApiEndpoints {
  // Use 10.0.2.2 for Android Emulator to access localhost
  // Use http://localhost:5001/terapia-4bb02/us-central1/api/v1 for backend
  // For now, assuming standard Firebase Functions emulator port
  // Production URL
  static const String baseUrl = 'https://us-central1-terapia-4bb02.cloudfunctions.net/api/api/v1';
  
  static const String authRegister = '/auth/register';
  static const String numerologyPreview = '/numerology/preview';
  static const String numerologyGenerate = '/numerology/generate';
  static const String grabovoiPreview = '/grabovoi/preview';
  static const String grabovoiGenerate = '/grabovoi/generate';
  static const String protocolsGenerate = '/protocols/generate';
  static const String protocolsIndex = '/protocols/index'; // + /:tipo
  static const String protocolsDetail = '/protocols'; // + /:id
  
  // Runas
  static const String runasPreview = '/runas/preview';
  static const String runasGenerate = '/runas/generate';
  static const String runasSearch = '/runas/search';
  static const String runasHistory = '/runas/history';
  static const String runasProtocols = '/runas/protocols';
}
