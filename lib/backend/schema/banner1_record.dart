import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class Banner1Record extends FirestoreRecord {
  Banner1Record._(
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
          ? parent.collection('banner1')
          : FirebaseFirestore.instance.collectionGroup('banner1');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('banner1').doc(id);

  static Stream<Banner1Record> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => Banner1Record.fromSnapshot(s));

  static Future<Banner1Record> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => Banner1Record.fromSnapshot(s));

  static Banner1Record fromSnapshot(DocumentSnapshot snapshot) =>
      Banner1Record._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static Banner1Record getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      Banner1Record._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'Banner1Record(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is Banner1Record &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createBanner1RecordData({
  String? imagem,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'imagem': imagem,
    }.withoutNulls,
  );

  return firestoreData;
}

class Banner1RecordDocumentEquality implements Equality<Banner1Record> {
  const Banner1RecordDocumentEquality();

  @override
  bool equals(Banner1Record? e1, Banner1Record? e2) {
    return e1?.imagem == e2?.imagem;
  }

  @override
  int hash(Banner1Record? e) => const ListEquality().hash([e?.imagem]);

  @override
  bool isValidKey(Object? o) => o is Banner1Record;
}
