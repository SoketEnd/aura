import 'dart:developer';

import 'package:messenger/bloc/chats/chats_bloc.dart';
import 'package:messenger/bloc/chats/messages_bloc.dart';
import 'package:signalr_netcore/signalr_client.dart';

class ChatService {
  late HubConnection connection;
  ChatsBloc? chatsBloc;
  MessagesBloc? messagesBloc;
  ChatService({this.chatsBloc, this.messagesBloc});

  Future<void> connectToChat(String jwtToken) async {
    connection = HubConnectionBuilder()
        .withUrl(
          'http://10.15.23.51:5235/chat',  // ваш сервер
          options: HttpConnectionOptions(
            accessTokenFactory: () async => jwtToken,
          ),
        )
        .build();

       listenMessages(); 

      await connection.start();
      print('SignalR connected');
  }

  void listenMessages() {
    connection.on('ReceiveMessage', (args) {
      final data = args![0] as Map<String, dynamic>;

      final fromUserId = data['fromUserId'];
      final message = data['message'];
      
      if(chatsBloc != null)
      {
        for(Chat chat in chatsBloc!.chats)
        {
          if(chat.id == fromUserId)
          {
            DateTime now = DateTime.now();
            chat.lastMessage = message;
            chatsBloc!.add(LoadChats());
            messagesBloc!.add(ReceiveMessage(chatId: fromUserId, messageText: message, timeStamp: "${now.hour}:${now.minute}"));
            return;
          }
        }
        
        DateTime now = DateTime.now();
        messagesBloc!.add(ReceiveMessage(chatId: fromUserId, messageText: message, timeStamp: "${now.hour}:${now.minute}"));
        chatsBloc!.add(CreateChat(id: fromUserId));
        chatsBloc!.chats[fromUserId].lastMessage = message;   
        chatsBloc!.add(LoadChats());
      }
    });
  }

  Future<void> sendMessage(
    String toUserId,
    String text,
    MessagesBloc bloc
  ) async {
    await connection.invoke(
      'SendMessage',
      args: [toUserId, text],
    );
    DateTime now = DateTime.now();
    bloc.add(SendMessage(chatId: toUserId, status: "sent", messageText: text, timeStamp: "${now.hour}:${now.minute}"));
  }
}

