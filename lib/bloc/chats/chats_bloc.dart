import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/repository/user_repository.dart';
import 'package:messenger/services/chat_service.dart';

class Chat {
  final String id;
  final String title;
  String lastMessage;
  final String? avatarUrl;

  Chat({
    required this.id,
    required this.title,
    required this.lastMessage,
    this.avatarUrl
  });
}

//
//  EVENTS
//

abstract class ChatsEvent {}
class CreateChat extends ChatsEvent {
  final String id;
  final String selfId;

  CreateChat({required this.id, this.selfId = "-1"});
}

class MessageReceived extends ChatsEvent {
  final String fromUserId;
  final String text;

  MessageReceived({
    required this.fromUserId,
    required this.text,
  });
}

class LoadChats extends ChatsEvent {}

class OpenChat extends ChatsEvent {
  final String chatId;
  OpenChat(this.chatId);
}

//
//  STATES
//

abstract class ChatsState {
  final String? errorMessage;
  ChatsState({this.errorMessage});
}

class ChatInitial extends ChatsState {}

class ChatsLoading extends ChatsState {}

class ChatsLoaded extends ChatsState {
  final List<Chat> chats;
  final String? errorMessage;
  ChatsLoaded(this.chats, {this.errorMessage});
}

class ChatOpened extends ChatsState {
  final String chatId;
  ChatOpened(this.chatId);
}

class ChatsError extends ChatsState {
  final String message;
  ChatsError(this.message);
}

//
//  BLOC
//

class ChatsBloc extends Bloc<ChatsEvent, ChatsState> {
  final String baseUrl;
  final ChatService chatService;
  final List<Chat> chats = [];

  bool isChatAvailable(String id)
  {
    for(Chat chat in chats)
    {
      if(chat.id == id)
      {
        return true;
      }
    }

    return false;
  }

  ChatsBloc({required this.baseUrl, required this.chatService}) : super(ChatsLoading()) {
    chatService.chatsBloc = this;
    UserRepository userRepository = UserRepository(baseUrl: baseUrl);

    emit(ChatsLoaded(List.from(chats)));

    on<LoadChats>((event, emit) {
      
      emit(ChatsLoaded(List.from(chats)));
    });
    
    on<CreateChat>((event, emit) async {
      if(event.id.isEmpty)
      {
        emit(ChatsLoaded(List.from(chats), errorMessage: "Id пустой"));
      }
      else {
        var user = await userRepository.getUserById(int.parse(event.id));
        bool isError = false;

        if(event.id == event.selfId)
        {
          emit(ChatsLoaded(List.from(chats), errorMessage: "${event.id} - Ваш Id"));
          isError = true;
        }
        else if(isChatAvailable(event.id))
        {
          emit(ChatsLoaded(List.from(chats), errorMessage: "Уже есть чат с этим пользователем!"));
          isError = true;
        }

        if(!isError)
        {
          if(user != null)
          {
            chats.add(Chat(id: event.id, title: user["username"], lastMessage: "", avatarUrl:  user["avatar"]));

            emit(ChatsLoaded(List.from(chats),));
          }
          else
          {
            emit(ChatsLoaded(List.from(chats), errorMessage: "Пользователь не найден"));
          }
        }
      }
    });

    on<OpenChat>((event, emit) {
      emit(ChatOpened(event.chatId));
    });
  }
}