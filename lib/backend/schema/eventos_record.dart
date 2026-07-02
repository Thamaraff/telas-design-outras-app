import 'dart:async';

import '/backend/algolia/serialization_util.dart';
import '/backend/algolia/algolia_manager.dart';
import 'package:collection/collection.dart';

import '/backend/schema/util/firestore_util.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class EventosRecord extends FirestoreRecord {
  EventosRecord._(
    DocumentReference reference,
    Map<String, dynamic> data,
  ) : super(reference, data) {
    _initializeFields();
  }

  // "Descricao" field.
  String? _descricao;
  String get descricao => _descricao ?? '';
  bool hasDescricao() => _descricao != null;

  // "Categorias" field.
  String? _categorias;
  String get categorias => _categorias ?? '';
  bool hasCategorias() => _categorias != null;

  // "Data" field.
  String? _data;
  String get data => _data ?? '';
  bool hasData() => _data != null;

  // "Imagem" field.
  String? _imagem;
  String get imagem => _imagem ?? '';
  bool hasImagem() => _imagem != null;

  // "Nome" field.
  String? _nome;
  String get nome => _nome ?? '';
  bool hasNome() => _nome != null;

  // "Site" field.
  String? _site;
  String get site => _site ?? '';
  bool hasSite() => _site != null;

  // "local" field.
  String? _local;
  String get local => _local ?? '';
  bool hasLocal() => _local != null;

  // "preco" field.
  double? _preco;
  double get preco => _preco ?? 0.0;
  bool hasPreco() => _preco != null;

  // "locLatLong" field.
  LatLng? _locLatLong;
  LatLng? get locLatLong => _locLatLong;
  bool hasLocLatLong() => _locLatLong != null;

  // "publico" field.
  bool? _publico;
  bool get publico => _publico ?? false;
  bool hasPublico() => _publico != null;

  // "horario" field.
  String? _horario;
  String get horario => _horario ?? '';
  bool hasHorario() => _horario != null;

  // "userRef" field.
  DocumentReference? _userRef;
  DocumentReference? get userRef => _userRef;
  bool hasUserRef() => _userRef != null;

  // "frontpage" field.
  bool? _frontpage;
  bool get frontpage => _frontpage ?? false;
  bool hasFrontpage() => _frontpage != null;

  // "palavraschave" field.
  String? _palavraschave;
  String get palavraschave => _palavraschave ?? '';
  bool hasPalavraschave() => _palavraschave != null;

  // "online" field.
  bool? _online;
  bool get online => _online ?? false;
  bool hasOnline() => _online != null;

  // "isFeatured" field.
  bool? _isFeatured;
  bool get isFeatured => _isFeatured ?? false;
  bool hasIsFeatured() => _isFeatured != null;

  // "featuredUntil" field.
  DateTime? _featuredUntil;
  DateTime? get featuredUntil => _featuredUntil;
  bool hasFeaturedUntil() => _featuredUntil != null;

  // "featuredRequested" field.
  bool? _featuredRequested;
  bool get featuredRequested => _featuredRequested ?? false;
  bool hasFeaturedRequested() => _featuredRequested != null;

  // "startDateTime" field.
  DateTime? _startDateTime;
  DateTime? get startDateTime => _startDateTime;
  bool hasStartDateTime() => _startDateTime != null;

  // "endDateTime" field.
  DateTime? _endDateTime;
  DateTime? get endDateTime => _endDateTime;
  bool hasEndDateTime() => _endDateTime != null;

  // "archiveUntil" field.
  DateTime? _archiveUntil;
  DateTime? get archiveUntil => _archiveUntil;
  bool hasArchiveUntil() => _archiveUntil != null;

  // "isMultiDayEvent" field.
  bool? _isMultiDayEvent;
  bool get isMultiDayEvent => _isMultiDayEvent ?? false;
  bool hasIsMultiDayEvent() => _isMultiDayEvent != null;

  // "region" field.
  String? _region;
  String get region => _region ?? '';
  bool hasRegion() => _region != null;

  // "regionLabel" field.
  String? _regionLabel;
  String get regionLabel => _regionLabel ?? '';
  bool hasRegionLabel() => _regionLabel != null;

  // "organizerName" field.
  String? _organizerName;
  String get organizerName => _organizerName ?? '';
  bool hasOrganizerName() => _organizerName != null;

  // "organizerInstagram" field.
  String? _organizerInstagram;
  String get organizerInstagram => _organizerInstagram ?? '';
  bool hasOrganizerInstagram() => _organizerInstagram != null;

  // "organizerImage" field.
  String? _organizerImage;
  String get organizerImage => _organizerImage ?? '';
  bool hasOrganizerImage() => _organizerImage != null;

  void _initializeFields() {
    _descricao = snapshotData['Descricao'] as String?;
    _categorias = snapshotData['Categorias'] as String?;
    _data = snapshotData['Data'] as String?;
    _imagem = snapshotData['Imagem'] as String?;
    _nome = snapshotData['Nome'] as String?;
    _site = snapshotData['Site'] as String?;
    _local = snapshotData['local'] as String?;
    _preco = castToType<double>(snapshotData['preco']);
    _locLatLong = snapshotData['locLatLong'] as LatLng?;
    _publico = snapshotData['publico'] as bool?;
    _horario = snapshotData['horario'] as String?;
    _userRef = snapshotData['userRef'] as DocumentReference?;
    _frontpage = snapshotData['frontpage'] as bool?;
    _palavraschave = snapshotData['palavraschave'] as String?;
    _online = snapshotData['online'] as bool?;
    _isFeatured = snapshotData['isFeatured'] as bool?;
    _featuredUntil = snapshotData['featuredUntil'] as DateTime?;
    _featuredRequested = snapshotData['featuredRequested'] as bool?;
    _startDateTime = snapshotData['startDateTime'] as DateTime?;
    _endDateTime = snapshotData['endDateTime'] as DateTime?;
    _archiveUntil = snapshotData['archiveUntil'] as DateTime?;
    _isMultiDayEvent = snapshotData['isMultiDayEvent'] as bool?;
    _region = snapshotData['region'] as String?;
    _regionLabel = snapshotData['regionLabel'] as String?;
    _organizerName = snapshotData['organizerName'] as String?;
    _organizerInstagram = snapshotData['organizerInstagram'] as String?;
    _organizerImage = snapshotData['organizerImage'] as String?;
  }

  static CollectionReference get collection =>
      FirebaseFirestore.instance.collection('Eventos');

  static Stream<EventosRecord> getDocument(DocumentReference ref) =>
      ref.snapshots().map((s) => EventosRecord.fromSnapshot(s));

  static Future<EventosRecord> getDocumentOnce(DocumentReference ref) =>
      ref.get().then((s) => EventosRecord.fromSnapshot(s));

  static EventosRecord fromSnapshot(DocumentSnapshot snapshot) =>
      EventosRecord._(
        snapshot.reference,
        mapFromFirestore(snapshot.data() as Map<String, dynamic>),
      );

  static EventosRecord getDocumentFromData(
    Map<String, dynamic> data,
    DocumentReference reference,
  ) =>
      EventosRecord._(reference, mapFromFirestore(data));

  static EventosRecord fromAlgolia(AlgoliaObjectSnapshot snapshot) =>
      EventosRecord.getDocumentFromData(
        {
          'Descricao': snapshot.data['Descricao'],
          'Categorias': snapshot.data['Categorias'],
          'Data': snapshot.data['Data'],
          'Imagem': snapshot.data['Imagem'],
          'Nome': snapshot.data['Nome'],
          'Site': snapshot.data['Site'],
          'local': snapshot.data['local'],
          'preco': convertAlgoliaParam(
            snapshot.data['preco'],
            ParamType.double,
            false,
          ),
          'locLatLong': convertAlgoliaParam(
            snapshot.data,
            ParamType.LatLng,
            false,
          ),
          'publico': snapshot.data['publico'],
          'horario': snapshot.data['horario'],
          'userRef': convertAlgoliaParam(
            snapshot.data['userRef'],
            ParamType.DocumentReference,
            false,
          ),
          'frontpage': snapshot.data['frontpage'],
          'palavraschave': snapshot.data['palavraschave'],
          'online': snapshot.data['online'],
          'isFeatured': snapshot.data['isFeatured'],
          'featuredUntil': convertAlgoliaParam(
            snapshot.data['featuredUntil'],
            ParamType.DateTime,
            false,
          ),
          'featuredRequested': snapshot.data['featuredRequested'],
          'startDateTime': convertAlgoliaParam(
            snapshot.data['startDateTime'],
            ParamType.DateTime,
            false,
          ),
          'endDateTime': convertAlgoliaParam(
            snapshot.data['endDateTime'],
            ParamType.DateTime,
            false,
          ),
          'archiveUntil': convertAlgoliaParam(
            snapshot.data['archiveUntil'],
            ParamType.DateTime,
            false,
          ),
          'isMultiDayEvent': snapshot.data['isMultiDayEvent'],
          'region': snapshot.data['region'],
          'regionLabel': snapshot.data['regionLabel'],
          'organizerName': snapshot.data['organizerName'],
          'organizerInstagram': snapshot.data['organizerInstagram'],
          'organizerImage': snapshot.data['organizerImage'],
        },
        EventosRecord.collection.doc(snapshot.objectID),
      );

  static Future<List<EventosRecord>> search({
    String? term,
    FutureOr<LatLng>? location,
    int? maxResults,
    double? searchRadiusMeters,
    bool useCache = false,
  }) =>
      FFAlgoliaManager.instance
          .algoliaQuery(
            index: 'Eventos',
            term: term,
            maxResults: maxResults,
            location: location,
            searchRadiusMeters: searchRadiusMeters,
            useCache: useCache,
          )
          .then((r) => r.map(fromAlgolia).toList());

  @override
  String toString() =>
      'EventosRecord(reference: ${reference.path}, data: $snapshotData)';

  @override
  int get hashCode => reference.path.hashCode;

  @override
  bool operator ==(other) =>
      other is EventosRecord &&
      reference.path.hashCode == other.reference.path.hashCode;
}

Map<String, dynamic> createEventosRecordData({
  String? descricao,
  String? categorias,
  String? data,
  String? imagem,
  String? nome,
  String? site,
  String? local,
  double? preco,
  LatLng? locLatLong,
  bool? publico,
  String? horario,
  DocumentReference? userRef,
  bool? frontpage,
  String? palavraschave,
  bool? online,
  bool? isFeatured,
  DateTime? featuredUntil,
  bool? featuredRequested,
  DateTime? startDateTime,
  DateTime? endDateTime,
  DateTime? archiveUntil,
  bool? isMultiDayEvent,
  String? region,
  String? regionLabel,
  String? organizerName,
  String? organizerInstagram,
  String? organizerImage,
}) {
  final firestoreData = mapToFirestore(
    <String, dynamic>{
      'Descricao': descricao,
      'Categorias': categorias,
      'Data': data,
      'Imagem': imagem,
      'Nome': nome,
      'Site': site,
      'local': local,
      'preco': preco,
      'locLatLong': locLatLong,
      'publico': publico,
      'horario': horario,
      'userRef': userRef,
      'frontpage': frontpage,
      'palavraschave': palavraschave,
      'online': online,
      'isFeatured': isFeatured,
      'featuredUntil': featuredUntil,
      'featuredRequested': featuredRequested,
      'startDateTime': startDateTime,
      'endDateTime': endDateTime,
      'archiveUntil': archiveUntil,
      'isMultiDayEvent': isMultiDayEvent,
      'region': region,
      'regionLabel': regionLabel,
      'organizerName': organizerName,
      'organizerInstagram': organizerInstagram,
      'organizerImage': organizerImage,
    }.withoutNulls,
  );

  return firestoreData;
}

class EventosRecordDocumentEquality implements Equality<EventosRecord> {
  const EventosRecordDocumentEquality();

  @override
  bool equals(EventosRecord? e1, EventosRecord? e2) {
    return e1?.descricao == e2?.descricao &&
        e1?.categorias == e2?.categorias &&
        e1?.data == e2?.data &&
        e1?.imagem == e2?.imagem &&
        e1?.nome == e2?.nome &&
        e1?.site == e2?.site &&
        e1?.local == e2?.local &&
        e1?.preco == e2?.preco &&
        e1?.locLatLong == e2?.locLatLong &&
        e1?.publico == e2?.publico &&
        e1?.horario == e2?.horario &&
        e1?.userRef == e2?.userRef &&
        e1?.frontpage == e2?.frontpage &&
        e1?.palavraschave == e2?.palavraschave &&
        e1?.online == e2?.online &&
        e1?.isFeatured == e2?.isFeatured &&
        e1?.featuredUntil == e2?.featuredUntil &&
        e1?.featuredRequested == e2?.featuredRequested &&
        e1?.startDateTime == e2?.startDateTime &&
        e1?.endDateTime == e2?.endDateTime &&
        e1?.archiveUntil == e2?.archiveUntil &&
        e1?.isMultiDayEvent == e2?.isMultiDayEvent &&
        e1?.region == e2?.region &&
        e1?.regionLabel == e2?.regionLabel &&
        e1?.organizerName == e2?.organizerName &&
        e1?.organizerInstagram == e2?.organizerInstagram &&
        e1?.organizerImage == e2?.organizerImage;
  }

  @override
  int hash(EventosRecord? e) => const ListEquality().hash([
        e?.descricao,
        e?.categorias,
        e?.data,
        e?.imagem,
        e?.nome,
        e?.site,
        e?.local,
        e?.preco,
        e?.locLatLong,
        e?.publico,
        e?.horario,
        e?.userRef,
        e?.frontpage,
        e?.palavraschave,
        e?.online,
        e?.isFeatured,
        e?.featuredUntil,
        e?.featuredRequested,
        e?.startDateTime,
        e?.endDateTime,
        e?.archiveUntil,
        e?.isMultiDayEvent,
        e?.region,
        e?.regionLabel,
        e?.organizerName,
        e?.organizerInstagram,
        e?.organizerImage
      ]);

  @override
  bool isValidKey(Object? o) => o is EventosRecord;
}
