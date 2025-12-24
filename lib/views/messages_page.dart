import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/bloc/chats/messages_bloc.dart';
import 'package:messenger/data/app_theme.dart';
import 'package:messenger/main.dart';
import 'package:messenger/services/chat_service.dart';

class MessagesPage extends StatefulWidget {
  final String chatId;
  final String oponnentUsername;
  final String? avatarUrl;
  final ChatService chatService;

  Widget ChatFront()
  {
    if(avatarUrl == null)
    {
      return Row(
        children: [
          Container(width: 55, height: 55, decoration: BoxDecoration(color: AppTheme.bottomNavigationColor, borderRadius: BorderRadius.only(topRight: Radius.circular(17), bottomRight: Radius.circular(17), bottomLeft: Radius.circular(17), topLeft: Radius.circular(5)),), 
            child: Center(child: Text(oponnentUsername[0], style: TextStyle(color: AppTheme.mainYellowColor, fontSize: 35, fontFamily: "Montserrat"),))),
          SizedBox(width: 20,),
          Text(oponnentUsername, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),)
        ],
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.only(topRight: Radius.circular(17), bottomRight: Radius.circular(17), bottomLeft: Radius.circular(17), topLeft: Radius.circular(5)),
        child: Image.network(avatarUrl!),
      ),
    );
    
  }

  MessagesPage({super.key, required this.oponnentUsername, required this.chatId, required this.avatarUrl, required this.chatService});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  double maxMessageWidth = 0; //  Init later in InitState with ScreenWidth*0.7
  TextEditingController messageController = TextEditingController();

  // Widget for user message
  Widget myMessage(String message, String timeStamp, String status)
  {
    return Align(alignment: Alignment.centerRight, child: 
      Container(decoration: BoxDecoration(color: AppTheme.appBarColor, borderRadius: BorderRadius.only(topLeft: Radius.circular(20), bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20), topRight: Radius.circular(5))),
      padding: EdgeInsets.only(top: 10, left: 15, right: 10),
      margin: EdgeInsets.only(bottom: 5), 
        constraints: BoxConstraints(maxWidth: maxMessageWidth), child: 
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(message, softWrap: true, style: 
                TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 5,),
              Row(mainAxisAlignment: MainAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
                Text(timeStamp, style: TextStyle(fontSize: 10),), 
                SizedBox(width: 4,), 
                SizedBox(height:10, child: Stack(children: [
                  Image.asset("assets/icons/sended_icon.png", fit: BoxFit.fitHeight,),
                  status == "sent" ? Image.asset("assets/icons/readed_icon.png", fit: BoxFit.fitHeight,) : SizedBox()
                  ])
                ),
              ],),
              SizedBox(height: 5,)
            ],
          ),
      )
    );
  }

  // Widget for companion message
  Widget companionMessage(String message, String timeStamp)
  {
    return Align(alignment: Alignment.centerLeft, child: 
      Container(decoration: BoxDecoration(color: AppTheme.appBarColor, borderRadius: BorderRadius.only(topLeft: Radius.circular(5), bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20), topRight: Radius.circular(20))),
      padding: EdgeInsets.only(top: 10, left: 10, right: 15), 
      margin: EdgeInsets.only(bottom: 5), 
        constraints: BoxConstraints(maxWidth: maxMessageWidth), child: 
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(message, softWrap: true, style: 
                TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 5,),
              Text(timeStamp, style: TextStyle(fontSize: 10),),
              SizedBox(height: 5,)
            ],
          ),
      )
    );
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    maxMessageWidth = MediaQuery.of(context).size.width * 0.7;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: AppBar(toolbarHeight: 70, titleSpacing: 0, title: widget.ChatFront(),),  

    body: 
        Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 15, left: 15),
              child: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: BlocBuilder<MessagesBloc, MessagesState>(
                  builder: (context, state) {
                    if(state is MessagesLoaded)
                    {
                      if(state.messages != null && state.messages!.isNotEmpty)
                      {
                        return ListView.builder(itemCount: state.messages!.length + 2, itemBuilder: (context, index) {
                          if(index == state.messages!.length + 1)  // * + 1 because first we add sized box to seperate message from appbar
                          {
                            return SizedBox(height: 100,);  // * bottom padding size
                          }
                          else if(index == 0)
                          {
                            return SizedBox(height: 15,); // * top padding size
                          }
                
                          final Message currentMessage = state.messages![index-1];
                
                          return currentMessage.isMe ? myMessage(currentMessage.text, currentMessage.timeStamp, currentMessage.status!) : companionMessage(currentMessage.text, currentMessage.timeStamp); // *  - 1 because firt we add sizedbox
                          },);
                      }
                    
                    }

                    return ListView();  // TODO: Loading Screen
                
                  },
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                width: MediaQuery.of(context).size.width,
                color: AppTheme.mainGreyColor,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: TextField(controller: messageController, maxLines: 4, minLines: 1, decoration: InputDecoration(suffixIcon: IconButton(onPressed: () {
                      if(messageController.text != "")
                      {
                        FocusScope.of(context).unfocus();
                        widget.chatService.sendMessage(widget.chatId, messageController.text, context.read<MessagesBloc>());
                        messageController = TextEditingController();
                      }
                    }, icon: Icon(Icons.send, color: AppTheme.mainYellowColor,)), fillColor: AppTheme.messageBoxColor, filled: true, hintText: "Сообщение",labelStyle: TextStyle(color: AppTheme.mainTextColor), focusColor: AppTheme.mainYellowColor,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(width: 0, style: BorderStyle.none))),),
                ),
              ),
            )
          ],
        )
      );
  }
}