import 'package:eggsplore/model/message.dart';
import 'package:eggsplore/service/message_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final chatProvider = StreamProvider<List<ChatContact>>((ref) {
  return MessageService.watchInbox();
});
