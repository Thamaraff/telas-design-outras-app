import 'dart:async';

import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class ComprasUsuarioRecord extends FirestoreRecord {
  ComprasUsuarioRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "ID_Pagamento" field.
  String? _iDPagamento;
  String get iDPagamento => _iDPagamento ?? '';
  bool hasIDPagamento() => _iDPagamento != null;

  // "Status" field.
  String? _status;
  String get status => _status ?? '';
  bool hasStatus() => _status != null;

  // "Data" field.
  DateTime? _data;
  DateTime? get data => _data;
  bool hasData() => _data != null;

  // "userRef" field.
  DocumentReference? _userRef;
  DocumentReference? get userRef => _userRef;
  bool hasUserRef() => _userRef != null;

  // "NomeProduto" field.
  String? _nomeProduto;
  String get nomeProduto => _nomeProduto ?? '';
  bool hasNomeProduto() => _nomeProduto != null;

  // "FotoProduto" field.
  String? _fotoProduto;
  String get fotoProduto => _fotoProduto ?? '';
  bool hasFotoProduto() => _fotoProduto != null;

  void _initializeFields() {
    _iDPagamento = snapshotData['ID_Pagamento'] as String?;
    _status = snapshotData['Status'] as String?;
    _data = snapshotData['Data'] as DateTime?;
    _userRef = snapshotData['userRef'] as DocumentReference?;
    _nomeProduto = snapshotData['NomeProduto'] as String?;
    _fotoProduto = snapshotData['FotoProduto'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('ComprasUsuario');

  static Stream<ComprasUsuarioRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => ComprasUsuarioRecord.fromSnapshot(s));

  static Future<ComprasUsuarioRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => ComprasUsuarioRecord.fromSnapshot(s));

  static ComprasUsuarioRecord fromSnapshot(DocumentSnapshot snapshot) =>
      ComprasUsuarioRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static ComprasUsuarioRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      ComprasUsuarioRecord._(reference, mapFromFirestore(data));

  @override
  String toString() =>
      'ComprasUsuarioRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is ComprasUsuarioRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createComprasUsuarioRecordData({
  String? iDPagamento,
  String? status,
  DateTime? data,
  DocumentReference? userRef,
  String? nomeProduto,
  String? fotoProduto,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'ID_Pagamento': iDPagamento,
      'Status': status,
      'Data': data,
      'userRef': userRef,
      'NomeProduto': nomeProduto,
      'FotoProduto': fotoProduto,
    }.withoutNulls,
  );

  return firestoreData;
}

class ComprasUsuarioRecordDocumentEquality
    implements Equality<ComprasUsuarioRecord> {
  const ComprasUsuarioRecordDocumentEquality();

  @override
  bool equals(ComprasUsuarioRecord? e1, ComprasUsuarioRecord? e2) {
    return e1?.iDPagamento == e2?.iDPagamento &&
        e1?.status == e2?.status &&
        e1?.data == e2?.data &&
        e1?.userRef == e2?.userRef &&
        e1?.nomeProduto == e2?.nomeProduto &&
        e1?.fotoProduto == e2?.fotoProduto;
  }

  @override
  int hash(ComprasUsuarioRecord? e) => const ListEquality().hash([
        e?.iDPagamento,
        e?.status,
        e?.data,
        e?.userRef,
        e?.nomeProduto,
        e?.fotoProduto
      ]);

  @override
  bool isValidKey(Object? o) => o is ComprasUsuarioRecord;
}
