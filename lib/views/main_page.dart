import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/bloc/auth/auth_bloc.dart';
import 'package:messenger/bloc/chats/chats_bloc.dart';
import 'package:messenger/bloc/chats/messages_bloc.dart';
import 'package:messenger/data/app_theme.dart';
import 'package:messenger/modules/chat_widget.dart';
import 'package:messenger/modules/custom_bottom_bar.dart';
import 'package:messenger/modules/chat_search.dart';
import 'package:messenger/services/chat_service.dart';
import 'package:messenger/views/login_page.dart';

ValueNotifier<int> currentPageIndex = ValueNotifier(0);

class MainPage extends StatefulWidget {
  String username;
  String id;
  ChatService chatService;

  MainPage({super.key, required this.username, required this.id, required this.chatService});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {

  @override
  void initState() {
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
  //  context.read<ChatsBloc>().add(LoadChats()); // Временное решение
    return BlocListener<ChatsBloc, ChatsState>(listener: (context, state) {
      if(state.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.errorMessage!), duration: Duration(milliseconds: 2000),));
      }
    },
      child: Scaffold(appBar: PreferredSize(
        preferredSize: Size.fromHeight(70),
        child: BlocBuilder<MessagesBloc, MessagesState>(
          builder: (context, state) {
            return ValueListenableBuilder(
            valueListenable: currentPageIndex,
            builder: (context, pageIndex, child) {
              return AppBar(actions: [pageIndex  == 0 ? Padding(
                padding: EdgeInsets.only(right: 15),
                child: IconButton(onPressed: (){}, icon: Icon(Icons.search), iconSize: 30, color: AppTheme.mainYellowColor,),
              ) : SizedBox()],
                title: pageIndex == 0 ? ChatSearch() : Text("Профиль", style: TextStyle(fontWeight: FontWeight.w200, fontSize: 20),),
                centerTitle: true,
                toolbarHeight: 70,
                leading: Builder(
                  builder: (context) {
                    return Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: IconButton(onPressed: (){Scaffold.of(context).openDrawer();}, padding: EdgeInsets.zero, icon: Icon(Icons.menu), iconSize: 30,),
                    );
                  }
                ),
              );
            }
          );
          }
        ),
      ),
        drawer: Drawer(child: Column(
          children: [
            SafeArea(top: true, child: TextButton(onPressed: (){
              context.read<AuthBloc>().add(BackToEmail()); 
               Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (context) => LoginPage(chatService: widget.chatService),));
              }, child: Text("Выйти", style: TextStyle(color: AppTheme.mainYellowColor),))),
          ],
        ),),
      
        bottomNavigationBar: CustomBottomBar(),
      
        body: ValueListenableBuilder(
          valueListenable: currentPageIndex,
          builder: (valueContext, pageIndex, child) {
            return pageIndex == 0 ? BlocBuilder<ChatsBloc, ChatsState>(builder: (blocContext, state) {
              if(state is ChatsLoaded)
              {
                return Stack(
                  children: [
                    ListView.builder(itemCount: state.chats.length, itemBuilder: (context, index) {
                      final  chat = state.chats[index];
                      return ChatWidget(chatId: chat.id, title: chat.title, avatarUrl: chat.avatarUrl, lastMessage: chat.lastMessage, chatService: widget.chatService,);
                    },),
      
                    Positioned(right: 15, bottom: 15, child: ElevatedButton(onPressed: (){
                      OverlayEntry? entry;
                      entry = OverlayEntry(builder: (overlayContext) {
                        return Stack(
                          children: [
                            Positioned.fill(child: GestureDetector(onTap: () {
                              entry?.remove();
                              entry = null;
                            }, child: Container(color: const Color.fromARGB(42, 0, 0, 0),))),
                            ChatSearchWidget(entry: entry, parentContext: context, selfId: widget.id,)
                          ],
                        );
                      },);
      
                      Overlay.of(context).insert(entry!);
                    }, style: ElevatedButton.styleFrom(shape: CircleBorder(), padding: EdgeInsets.all(20)), child: Icon(Icons.add, size: 30,)))
                  
                  ]
      
                );
              }
              return Text("Ошибка");
            },) : Text("Имя: ${widget.username} , id: ${widget.id}  ");
          }
        )
      ),
    );
  }
}


class ChatSearchWidget extends StatelessWidget {
  OverlayEntry? entry;
  TextEditingController idController = TextEditingController();
  BuildContext parentContext;
  final String selfId;

  ChatSearchWidget({super.key, required this.entry, required this.parentContext, required this.selfId});

  Widget CustomInputField({String labelText = "", String hintText = "", required TextEditingController controller})
  {
    return TextField(obscureText: false, controller: controller,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly
      ], decoration: 
      InputDecoration(labelText: labelText, hintText: hintText, labelStyle: TextStyle(color: AppTheme.mainTextColor), focusColor: AppTheme.mainYellowColor,
      focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppTheme.mainYellowColor), 
      borderRadius: BorderRadius.all(Radius.circular(10)),), 
      border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10)))),
    );
    
  }


  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: Material(
        color: Colors.transparent,
        child: Container(width: MediaQuery.of(context).size.width*0.8, constraints: BoxConstraints(maxWidth: 700), decoration: 
          BoxDecoration(
            color: AppTheme.bottomNavigationColor,
            borderRadius: BorderRadius.all(Radius.circular(30)),
            boxShadow: [BoxShadow(color: Colors.black, blurRadius: 20)]
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 20, height: 20,),
                  Expanded(child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text("Начать чат", textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontFamily: "Montserrat", fontWeight: FontWeight.normal, color: AppTheme.mainTextColor, decoration: TextDecoration.none),),
                  )),
                  IconButton(onPressed: (){
                      entry?.remove();
                      entry = null;
                    },  padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                    style: ButtonStyle(
                      padding: WidgetStateProperty.all(EdgeInsets.all(5)),
                      minimumSize: WidgetStateProperty.all(Size.zero),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    iconSize: 20,
                    icon: Icon(Icons.close)
                  )
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CustomInputField(controller: idController, labelText: "Введите ID", hintText: "ID пользователя"),
              ),
              SizedBox(height: 10,),
              ElevatedButton(onPressed: (){
                FocusScope.of(context).unfocus();
                parentContext.read<ChatsBloc>().add(CreateChat(id: idController.text, selfId: selfId));
                entry?.remove();
                entry = null;
              }, child: Text("Готово",)),
              SizedBox(height: 8,),
            ],),
          )
        ),
      ),
    );
  }
}