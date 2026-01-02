// lib/constants/interests.dart
import 'package:edda_app/models/interest.dart';

final allInterests = Interest.values;
final allInterestsRu = allInterests.map(InterestHelper.toRu).toList();
