import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ComidaRecord extends FirestoreRecord {
  ComidaRecord._(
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
          ? parent.collection('Comida')
          : FirebaseFirestore.instance.collectionGroup('Comida');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('Comida').doc(id);

  static Stream<ComidaRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ComidaRecord.fromSnapshot(s));

  static Future<ComidaRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ComidaRecord.fromSnapshot(s));

  static ComidaRecord fromSnapshot(DocumentSnapshot snapshot) => ComidaRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ComidaRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ComidaRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ComidaRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ComidaRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createComidaRecordData({
  String? imagem,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'imagem': imagem,
    }.withoutNulls,
  );

  return firestoreData;
}

class ComidaRecordDocumentEquality implements Equality<ComidaRecord> {
  const ComidaRecordDocumentEquality();

  @override
  bool equals(ComidaRecord? e1, ComidaRecord? e2) {
    return e1?.imagem == e2?.imagem;
  }

  @override
  int hash(ComidaRecord? e) => const ListEquality().hash([e?.imagem]);

  @override
  bool isValidKey(Object? o) => o is ComidaRecord;
}
