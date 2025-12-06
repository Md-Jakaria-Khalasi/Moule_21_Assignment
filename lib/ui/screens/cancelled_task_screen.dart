import 'package:flutter/material.dart';
import 'package:task_manager/ui/widgets/centered_circular_progress.dart';
import '../../data/models/task_model.dart';
import '../../data/services/network_caller.dart';
import '../../data/utils/urls.dart';
import '../widgets/snack_bar_message.dart';
import '../widgets/task_card.dart';

class CancelledTaskScreen extends StatefulWidget {
  const CancelledTaskScreen({super.key});

  @override
  State<CancelledTaskScreen> createState() => _CancelledTaskScreenState();
}

class _CancelledTaskScreenState extends State<CancelledTaskScreen> {

  bool _getCancelledTaskListInProgress = false;

  List<TaskModel> _cancelledTaskList = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getCancelledTaskList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            spacing: 8,
            children: [
              Visibility(
                visible: _getCancelledTaskListInProgress == false,
                replacement: CenteredCircularProgress(),
                child: ListView.separated(
                  itemBuilder: (context, index){
                    return TaskCard(taskModel: _cancelledTaskList[index], refreshList: (){
                      _getCancelledTaskList();
                    },);
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return SizedBox(height: 8,);
                  },
                  itemCount: _cancelledTaskList.length,
                  primary: false,
                  shrinkWrap: true,
                ),
              )
            ],
          ),
        ),
      ),
      // floatingActionButton: FloatingActionButton(onPressed: (){}, child: Icon(Icons.add),),
    );
  }

  Future<void> _getCancelledTaskList() async {
    _getCancelledTaskListInProgress = true;
    setState(() {});
    final NetworkResponse response = await NetworkCaller.getRequest(
      Urls.cancelledTaskUrl,
    );

    if (response.isSuccess) {
      List<TaskModel> list = [];
      for (Map<String, dynamic> jsonData in response.body['data']) {
        list.add(TaskModel.fromJson(jsonData));
      }
      _cancelledTaskList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage);
    }
    _getCancelledTaskListInProgress = false;
    setState(() {});
  }

}

