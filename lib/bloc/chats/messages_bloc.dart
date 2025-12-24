import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/repository/user_repository.dart';
import 'package:messenger/services/chat_service.dart';

class Message {
  final String id;
  final String text;
  final bool isMe;
  final String timeStamp;
  String? status = "";

  Message({
    required this.id,
    required this.text,
    required this.isMe,
    required this.timeStamp,
    this.status,
  });
}

//
//  EVENTS
//

abstract class MessagesEvent{}

class LoadMessages extends MessagesEvent {
  final String chatId;
  LoadMessages(this.chatId);
}

class SendMessage extends MessagesEvent {
  final String chatId;
  final String messageText;
  String? status;
  final String timeStamp; 
  SendMessage({required this.chatId, required this.messageText, required this.status, required this.timeStamp});
}

class ReceiveMessage extends MessagesEvent {
  final String chatId;
  final String messageText;
  final String timeStamp;

  ReceiveMessage({required this.chatId, required this.messageText, required this.timeStamp}); 
}

//  
//  STATES
//

abstract class MessagesState{}

class MessagesInitial extends MessagesState {}
class MessagesLoaded extends MessagesState {
  final List<Message>? messages;

  MessagesLoaded({required this.messages});
}


//
//  BLOC
//

class MessagesBloc extends Bloc<MessagesEvent, MessagesState> {
  final String baseUrl;
  final ChatService chatService;
  //  ChatId и список сообщений
  Map<String, List<Message>> messages = {
  // *  "2": [Message(id: "1", text: "Не моё сообщение", isMe: false, timeStamp: "22:42"), Message(id: "2", text: "Моё сообщение", isMe: true, timeStamp: "22:50", status: "sent")],
  // *  "1": [Message(id: "1", text: "Моё сообщение 2", isMe: true, timeStamp: "22:42"), Message(id: "2", text: "Не моё сообщение", isMe: false, status: "", timeStamp: "22:42")]
  };

  MessagesBloc({required this.baseUrl, required this.chatService}) : super(MessagesInitial())
  {
    log("message");
    UserRepository userRepository = UserRepository(baseUrl: baseUrl);
    chatService.messagesBloc = this;

    on<LoadMessages>((event, emit) {
      emit(MessagesLoaded(messages: messages[event.chatId]));
    },);

    on<SendMessage>((event, emit) {
      // 1. Создаём список сообщений для chatId, если ещё нет
      messages.putIfAbsent(event.chatId, () => []);

      // 2. Добавляем новое сообщение
      messages[event.chatId]!.add(
        Message(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: event.messageText,
          isMe: true,
          timeStamp: event.timeStamp,
          status: event.status,
        ),
      );

      // 3. Эмитим новое состояние
      emit(MessagesLoaded(
        messages: List.from(messages[event.chatId]!),
      ));
    });

    on<ReceiveMessage>((event, emit) {
      messages.putIfAbsent(event.chatId, () => []);

      messages[event.chatId]!.add(
        Message(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: event.messageText,
          isMe: false,
          timeStamp: event.timeStamp,
        ),
      );

      emit(MessagesLoaded(
        messages: List.from(messages[event.chatId]!),
      ));
    });
    
  }
}