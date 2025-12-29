import '../models/facture.dart';

class FactureStore {
 
  static final FactureStore _instance = FactureStore._internal();
  factory FactureStore() => _instance;
  FactureStore._internal();

  final List<Facture> factures = [];

  void addFacture(Facture f) {
    factures.add(f);
  }

  List<Facture> getAll() {
    return factures;
  }
}
