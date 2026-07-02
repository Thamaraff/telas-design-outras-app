import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ProdutoRecord extends FirestoreRecord {
  ProdutoRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "Nome" field.
  String? _nome;
  String get nome => _nome ?? '';
  bool hasNome() => _nome != null;

  // "Descricao" field.
  String? _descricao;
  String get descricao => _descricao ?? '';
  bool hasDescricao() => _descricao != null;

  // "ImagemProduto" field.
  String? _imagemProduto;
  String get imagemProduto => _imagemProduto ?? '';
  bool hasImagemProduto() => _imagemProduto != null;

  // "PrecoAssinatura" field.
  double? _precoAssinatura;
  double get precoAssinatura => _precoAssinatura ?? 0.0;
  bool hasPrecoAssinatura() => _precoAssinatura != null;

  // "PrecoAvulso" field.
  double? _precoAvulso;
  double get precoAvulso => _precoAvulso ?? 0.0;
  bool hasPrecoAvulso() => _precoAvulso != null;

  // "API_price" field.
  String? _aPIPrice;
  String get aPIPrice => _aPIPrice ?? '';
  bool hasAPIPrice() => _aPIPrice != null;

  // "Recorrencia_Assinatura" field.
  String? _recorrenciaAssinatura;
  String get recorrenciaAssinatura => _recorrenciaAssinatura ?? '';
  bool hasRecorrenciaAssinatura() => _recorrenciaAssinatura != null;

  // "Bool_Assinatura" field.
  bool? _boolAssinatura;
  bool get boolAssinatura => _boolAssinatura ?? false;
  bool hasBoolAssinatura() => _boolAssinatura != null;

  void _initializeFields() {
    _nome = snapshotData['Nome'] as String?;
    _descricao = snapshotData['Descricao'] as String?;
    _imagemProduto = snapshotData['ImagemProduto'] as String?;
    _precoAssinatura = castToType<double>(snapshotData['PrecoAssinatura']);
    _precoAvulso = castToType<double>(snapshotData['PrecoAvulso']);
    _aPIPrice = snapshotData['API_price'] as String?;
    _recorrenciaAssinatura = snapshotData['Recorrencia_Assinatura'] as String?;
    _boolAssinatura = snapshotData['Bool_Assinatura'] as bool?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('Produto');

  static Stream<ProdutoRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ProdutoRecord.fromSnapshot(s));

  static Future<ProdutoRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ProdutoRecord.fromSnapshot(s));

  static ProdutoRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ProdutoRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ProdutoRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ProdutoRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ProdutoRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ProdutoRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createProdutoRecordData({
  String? nome,
  String? descricao,
  String? imagemProduto,
  double? precoAssinatura,
  double? precoAvulso,
  String? aPIPrice,
  String? recorrenciaAssinatura,
  bool? boolAssinatura,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'Nome': nome,
      'Descricao': descricao,
      'ImagemProduto': imagemProduto,
      'PrecoAssinatura': precoAssinatura,
      'PrecoAvulso': precoAvulso,
      'API_price': aPIPrice,
      'Recorrencia_Assinatura': recorrenciaAssinatura,
      'Bool_Assinatura': boolAssinatura,
    }.withoutNulls,
  );

  return firestoreData;
}

class ProdutoRecordDocumentEquality implements Equality<ProdutoRecord> {
  const ProdutoRecordDocumentEquality();

  @override
  bool equals(ProdutoRecord? e1, ProdutoRecord? e2) {
    return e1?.nome == e2?.nome &&
        e1?.descricao == e2?.descricao &&
        e1?.imagemProduto == e2?.imagemProduto &&
        e1?.precoAssinatura == e2?.precoAssinatura &&
        e1?.precoAvulso == e2?.precoAvulso &&
        e1?.aPIPrice == e2?.aPIPrice &&
        e1?.recorrenciaAssinatura == e2?.recorrenciaAssinatura &&
        e1?.boolAssinatura == e2?.boolAssinatura;
  }

  @override
  int hash(ProdutoRecord? e) => const ListEquality().hash([
        e?.nome,
        e?.descricao,
        e?.imagemProduto,
        e?.precoAssinatura,
        e?.precoAvulso,
        e?.aPIPrice,
        e?.recorrenciaAssinatura,
        e?.boolAssinatura
      ]);

  @override
  bool isValidKey(Object? o) => o is ProdutoRecord;
}
