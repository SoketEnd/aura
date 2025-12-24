import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:messenger/bloc/auth/auth_bloc.dart';
import 'package:messenger/bloc/chats/messages_bloc.dart';
import 'package:messenger/data/app_theme.dart';
import 'package:messenger/services/chat_service.dart';
import 'package:messenger/views/login_page.dart';
import "package:flutter_bloc/flutter_bloc.dart";

void main() {
  Bloc.observer = MyBlocObserver();
  
  ChatService chatService = ChatService();
  
  runApp(MultiBlocProvider(providers: [BlocProvider(create: (context) => MessagesBloc(baseUrl: "http://10.15.23.51:5235", chatService: chatService),), BlocProvider(create: (context) => AuthBloc(baseUrl: "http://10.15.23.51:5235", chatService: chatService)),],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme(),
      home: LoginPage(chatService: chatService)
    ),
  ));
}

// 3️⃣ Создаём свой BlocObserver для отладки ошибок
class MyBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    log('Bloc Event: ${bloc.runtimeType}, Event: $event');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    log('Bloc Change: ${bloc.runtimeType}, Change: $change');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    log('Bloc Error in ${bloc.runtimeType}: $error\n$stackTrace');
  }
}
