import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class BemestarRecord extends FirestoreRecord {
  BemestarRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "imagem" field.
  String? _imagem;
  String get imagem => _imagem ?? '';
  bool hasImagem() => _imagem != null;

  DocumentReference get parentReference => reference.parent.parent!;

  void _initializeFields() {
    _imagem = snapshotData['imagem'] as String?;
  }

  static Query<Map<String, dynamic>> collection([DocumentReference? parent]) =>
      parent != null
          ? parent.collection('bemestar')
          : FirebaseFirestore.instance.collectionGroup('bemestar');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('bemestar').doc(id);

  static Stream<BemestarRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => BemestarRecord.fromSnapshot(s));

  static Future<BemestarRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => BemestarRecord.fromSnapshot(s));

  static BemestarRecord fromSnapshot(DocumentSnapshot snapshot) =>
      BemestarRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static BemestarRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      BemestarRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'BemestarRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is BemestarRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createBemestarRecordData({
  String? imagem,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'imagem': imagem,
    }.withoutNulls,
  );

  return firestoreData;
}

class BemestarRecordDocumentEquality implements Equality<BemestarRecord> {
  const BemestarRecordDocumentEquality();

  @override
  bool equals(BemestarRecord? e1, BemestarRecord? e2) {
    return e1?.imagem == e2?.imagem;
  }

  @override
  int hash(BemestarRecord? e) => const ListEquality().hash([e?.imagem]);

  @override
  bool isValidKey(Object? o) => o is BemestarRecord;
}
