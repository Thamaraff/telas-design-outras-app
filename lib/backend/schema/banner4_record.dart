import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class Banner4Record extends FirestoreRecord {
  Banner4Record._(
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
          ? parent.collection('banner4')
          : FirebaseFirestore.instance.collectionGroup('banner4');

  static DocumentReference createDoc(DocumentReference parent, {String? id}) =>
      parent.collection('banner4').doc(id);

  static Stream<Banner4Record> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => Banner4Record.fromSnapshot(s));

  static Future<Banner4Record> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => Banner4Record.fromSnapshot(s));

  static Banner4Record fromSnapshot(DocumentSnapshot snapshot) =>
      Banner4Record._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static Banner4Record getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      Banner4Record._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'Banner4Record(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is Banner4Record &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createBanner4RecordData({
  String? imagem,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'imagem': imagem,
    }.withoutNulls,
  );

  return firestoreData;
}

class Banner4RecordDocumentEquality implements Equality<Banner4Record> {
  const Banner4RecordDocumentEquality();

  @override
  bool equals(Banner4Record? e1, Banner4Record? e2) {
    return e1?.imagem == e2?.imagem;
  }

  @override
  int hash(Banner4Record? e) => const ListEquality().hash([e?.imagem]);

  @override
  bool isValidKey(Object? o) => o is Banner4Record;
}
