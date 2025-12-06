import 'package:flutter/material.dart';
import 'package:task_manager/data/models/task_count_model.dart';
import 'package:task_manager/data/models/task_model.dart';
import 'package:task_manager/data/services/network_caller.dart';
import 'package:task_manager/data/utils/urls.dart';
import 'package:task_manager/ui/widgets/centered_circular_progress.dart';
import '../widgets/snack_bar_message.dart';
import '../widgets/task_card.dart';

class ProgressTaskScreen extends StatefulWidget {
  const ProgressTaskScreen({super.key});

  @override
  State<ProgressTaskScreen> createState() => _ProgressTaskScreenState();
}

class _ProgressTaskScreenState extends State<ProgressTaskScreen> {

  bool _getProgressTaskListInPregress = false;

  List<TaskModel> _progressTaskList = [];
  List<TaskCountModel> _taskCountList = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getProgressTaskList();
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
                visible: _getProgressTaskListInPregress == false,
                replacement: CenteredCircularProgress(),
                child: ListView.separated(
                  itemBuilder: (context, index){
                    return TaskCard(taskModel: _progressTaskList[index], refreshList: () {
                      _getProgressTaskList();
                    },);
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return SizedBox(height: 8,);
                  },
                  itemCount: _progressTaskList.length,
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


  Future<void> _getProgressTaskList() async {
    _getProgressTaskListInPregress = true;
    setState(() {});
    final NetworkResponse response = await NetworkCaller.getRequest(
      Urls.progressTaskUrl,
    );

    if (response.isSuccess) {
      List<TaskModel> list = [];
      for (Map<String, dynamic> jsonData in response.body['data']) {
        list.add(TaskModel.fromJson(jsonData));
      }
      _progressTaskList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage);
    }
    _getProgressTaskListInPregress = false;
    setState(() {});
  }

}

