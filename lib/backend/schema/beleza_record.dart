import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class BelezaRecord extends FirestoreRecord {
  BelezaRecord._(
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
          ? parent.collection('beleza')
          : FirebaseFirestore.instance.collectionGroup('beleza');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('beleza').doc(id);

  static Stream<BelezaRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => BelezaRecord.fromSnapshot(s));

  static Future<BelezaRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => BelezaRecord.fromSnapshot(s));

  static BelezaRecord fromSnapshot(DocumentSnapshot snapshot) => BelezaRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static BelezaRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      BelezaRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'BelezaRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is BelezaRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createBelezaRecordData({
  String? imagem,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'imagem': imagem,
    }.withoutNulls,
  );

  return firestoreData;
}

class BelezaRecordDocumentEquality implements Equality<BelezaRecord> {
  const BelezaRecordDocumentEquality();

  @override
  bool equals(BelezaRecord? e1, BelezaRecord? e2) {
    return e1?.imagem == e2?.imagem;
  }

  @override
  int hash(BelezaRecord? e) => const ListEquality().hash([e?.imagem]);

  @override
  bool isValidKey(Object? o) => o is BelezaRecord;
}
