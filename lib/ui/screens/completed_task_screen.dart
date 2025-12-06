import 'package:flutter/material.dart';
import '../../data/models/task_model.dart';
import '../../data/services/network_caller.dart';
import '../../data/utils/urls.dart';
import '../widgets/centered_circular_progress.dart';
import '../widgets/snack_bar_message.dart';
import '../widgets/task_card.dart';

class CompletedTaskScreen extends StatefulWidget {
  const CompletedTaskScreen({super.key});

  @override
  State<CompletedTaskScreen> createState() => _CompletedTaskScreenState();
}

class _CompletedTaskScreenState extends State<CompletedTaskScreen> {

  bool _getCompletedTaskListInProgress = false;

  List<TaskModel> _completedTaskList = [];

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
                visible: _getCompletedTaskListInProgress == false,
                replacement: CenteredCircularProgress(),
                child: ListView.separated(
                  itemBuilder: (context, index){
                    return TaskCard(taskModel: _completedTaskList[index], refreshList: (){
                      _getCancelledTaskList();
                    },);
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return SizedBox(height: 8,);
                  },
                  itemCount: _completedTaskList.length,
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
    _getCompletedTaskListInProgress = true;
    setState(() {});
    final NetworkResponse response = await NetworkCaller.getRequest(
      Urls.completedTaskUrl,
    );

    if (response.isSuccess) {
      List<TaskModel> list = [];
      for (Map<String, dynamic> jsonData in response.body['data']) {
        list.add(TaskModel.fromJson(jsonData));
      }
      _completedTaskList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage);
    }
    _getCompletedTaskListInProgress = false;
    setState(() {});
  }

}

