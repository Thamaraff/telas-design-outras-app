import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class Banner2Record extends FirestoreRecord {
  Banner2Record._(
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
          ? parent.collection('banner2')
          : FirebaseFirestore.instance.collectionGroup('banner2');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('banner2').doc(id);

  static Stream<Banner2Record> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => Banner2Record.fromSnapshot(s));

  static Future<Banner2Record> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => Banner2Record.fromSnapshot(s));

  static Banner2Record fromSnapshot(DocumentSnapshot snapshot) =>
      Banner2Record._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static Banner2Record getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      Banner2Record._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'Banner2Record(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is Banner2Record &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createBanner2RecordData({
  String? imagem,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'imagem': imagem,
    }.withoutNulls,
  );

  return firestoreData;
}

class Banner2RecordDocumentEquality implements Equality<Banner2Record> {
  const Banner2RecordDocumentEquality();

  @override
  bool equals(Banner2Record? e1, Banner2Record? e2) {
    return e1?.imagem == e2?.imagem;
  }

  @override
  int hash(Banner2Record? e) => const ListEquality().hash([e?.imagem]);

  @override
  bool isValidKey(Object? o) => o is Banner2Record;
}
