import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class OutrosRecord extends FirestoreRecord {
  OutrosRecord._(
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
          ? parent.collection('outros')
          : FirebaseFirestore.instance.collectionGroup('outros');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('outros').doc(id);

  static Stream<OutrosRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => OutrosRecord.fromSnapshot(s));

  static Future<OutrosRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => OutrosRecord.fromSnapshot(s));

  static OutrosRecord fromSnapshot(DocumentSnapshot snapshot) => OutrosRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static OutrosRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      OutrosRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'OutrosRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is OutrosRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createOutrosRecordData({
  String? imagem,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'imagem': imagem,
    }.withoutNulls,
  );

  return firestoreData;
}

class OutrosRecordDocumentEquality implements Equality<OutrosRecord> {
  const OutrosRecordDocumentEquality();

  @override
  bool equals(OutrosRecord? e1, OutrosRecord? e2) {
    return e1?.imagem == e2?.imagem;
  }

  @override
  int hash(OutrosRecord? e) => const ListEquality().hash([e?.imagem]);

  @override
  bool isValidKey(Object? o) => o is OutrosRecord;
}
