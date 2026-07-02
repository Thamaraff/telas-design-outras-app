import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';
import '/backend/schema/util/schema_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class BannerRecord extends FirestoreRecord {
  BannerRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "imagem" field.
  String? _imagem;
  String get imagem => _imagem ?? '';
  bool hasImagem() => _imagem != null;

  // "website" field.
  String? _website;
  String get website => _website ?? '';
  bool hasWebsite() => _website != null;

  // "telefone" field.
  String? _telefone;
  String get telefone => _telefone ?? '';
  bool hasTelefone() => _telefone != null;

  // "periodo" field.
  String? _periodo;
  String get periodo => _periodo ?? '';
  bool hasPeriodo() => _periodo != null;

  // "userref" field.
  DocumentReference? _userref;
  DocumentReference? get userref => _userref;
  bool hasUserref() => _userref != null;

  // "nome" field.
  String? _nome;
  String get nome => _nome ?? '';
  bool hasNome() => _nome != null;

  // "popular" field.
  List<String>? _popular;
  List<String> get popular => _popular ?? const [];
  bool hasPopular() => _popular != null;

  void _initializeFields() {
    _imagem = snapshotData['imagem'] as String?;
    _website = snapshotData['website'] as String?;
    _telefone = snapshotData['telefone'] as String?;
    _periodo = snapshotData['periodo'] as String?;
    _userref = snapshotData['userref'] as DocumentReference?;
    _nome = snapshotData['nome'] as String?;
    _popular = getDataList(snapshotData['popular']);
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('banner');

  static Stream<BannerRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => BannerRecord.fromSnapshot(s));

  static Future<BannerRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => BannerRecord.fromSnapshot(s));

  static BannerRecord fromSnapshot(DocumentSnapshot snapshot) => BannerRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static BannerRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      BannerRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'BannerRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is BannerRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createBannerRecordData({
  String? imagem,
  String? website,
  String? telefone,
  String? periodo,
  DocumentReference? userref,
  String? nome,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'imagem': imagem,
      'website': website,
      'telefone': telefone,
      'periodo': periodo,
      'userref': userref,
      'nome': nome,
    }.withoutNulls,
  );

  return firestoreData;
}

class BannerRecordDocumentEquality implements Equality<BannerRecord> {
  const BannerRecordDocumentEquality();

  @override
  bool equals(BannerRecord? e1, BannerRecord? e2) {
    const listEquality = ListEquality();
    return e1?.imagem == e2?.imagem &&
        e1?.website == e2?.website &&
        e1?.telefone == e2?.telefone &&
        e1?.periodo == e2?.periodo &&
        e1?.userref == e2?.userref &&
        e1?.nome == e2?.nome &&
        listEquality.equals(e1?.popular, e2?.popular);
  }

  @override
  int hash(BannerRecord? e) => const ListEquality().hash([
        e?.imagem,
        e?.website,
        e?.telefone,
        e?.periodo,
        e?.userref,
        e?.nome,
        e?.popular
      ]);

  @override
  bool isValidKey(Object? o) => o is BannerRecord;
}
