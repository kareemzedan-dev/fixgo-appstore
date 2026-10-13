import 'package:cloud_firestore/cloud_firestore.dart';

bool? checksubscriptionExpired(DateTime? date) {
  print(date);
  print(Timestamp.now().toDate());
  print(date?.isAfter(Timestamp.now().toDate()));
  return date?.isBefore(Timestamp.now().toDate());
}
