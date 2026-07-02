import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class Banner3Record extends FirestoreRecord {
  Banner3Record._(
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
          ? parent.collection('banner3')
          : FirebaseFirestore.instance.collectionGroup('banner3');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('banner3').doc(id);

  static Stream<Banner3Record> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => Banner3Record.fromSnapshot(s));

  static Future<Banner3Record> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => Banner3Record.fromSnapshot(s));

  static Banner3Record fromSnapshot(DocumentSnapshot snapshot) =>
      Banner3Record._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static Banner3Record getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      Banner3Record._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'Banner3Record(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is Banner3Record &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createBanner3RecordData({
  String? imagem,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'imagem': imagem,
    }.withoutNulls,
  );

  return firestoreData;
}

class Banner3RecordDocumentEquality implements Equality<Banner3Record> {
  const Banner3RecordDocumentEquality();

  @override
  bool equals(Banner3Record? e1, Banner3Record? e2) {
    return e1?.imagem == e2?.imagem;
  }

  @override
  int hash(Banner3Record? e) => const ListEquality().hash([e?.imagem]);

  @override
  bool isValidKey(Object? o) => o is Banner3Record;
}
