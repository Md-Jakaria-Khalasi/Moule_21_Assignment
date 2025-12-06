import 'package:flutter/material.dart';
import 'package:task_manager/data/models/task_count_model.dart';
import 'package:task_manager/data/models/task_model.dart';
import 'package:task_manager/data/services/network_caller.dart';
import 'package:task_manager/data/utils/urls.dart';
import 'package:task_manager/ui/screens/add_new_task_screen.dart';
import 'package:task_manager/ui/widgets/snack_bar_message.dart';
import '../widgets/centered_circular_progress.dart';
import '../widgets/task_card.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  bool _getNewTaskListInPregress = false;
  bool _getTaskCountListInPregress = false;

  List<TaskModel> _newTaskList = [];
  List<TaskCountModel> _taskCountList = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getTaskCountList();
    _getNewTaskList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: RefreshIndicator(
            onRefresh: () async{
              _getTaskCountList();
              _getNewTaskList();
            },
            child: Column(
              spacing: 8,
              children: [
                _buildTaskSummaryListView(),

                Visibility(
                  visible: _getNewTaskListInPregress == false,
                  replacement: CenteredCircularProgress(),
                  child: ListView.separated(
                    itemBuilder: (context, index) {
                      return TaskCard(taskModel: _newTaskList[index], refreshList: () {
                        _getNewTaskList();
                        _getTaskCountList();
                      },);
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return SizedBox(height: 8);
                    },
                    itemCount: _newTaskList.length,
                    primary: false,
                    shrinkWrap: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onTapAddNewTask,
        child: Icon(Icons.add),
      ),
    );
  }

  void _onTapAddNewTask() {
    Navigator.pushNamed(context, AddNewTaskScreen.name);
  }

  //==================Sammary Card===============

  Widget _buildTaskSummaryListView() {
    return SizedBox(
      height: 70,
      child: Visibility(
        visible: _getTaskCountListInPregress == false,
        replacement: CenteredCircularProgress(),
        child: ListView.builder(
          itemCount: _taskCountList.length,
          scrollDirection: Axis.horizontal,
          itemBuilder: (context, index) {
            return Card(
              elevation: 0,
              color: Colors.white,
              margin: EdgeInsets.only(left: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(_taskCountList[index].sum.toString(), style: TextTheme.of(context).titleMedium),
                    Text(_taskCountList[index].id.toString(), style: TextTheme.of(context).labelSmall),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _getNewTaskList() async {
    _getNewTaskListInPregress = true;
    setState(() {});
    final NetworkResponse response = await NetworkCaller.getRequest(
      Urls.newTaskUrl,
    );

    if (response.isSuccess) {
      List<TaskModel> list = [];
      for (Map<String, dynamic> jsonData in response.body['data']) {
        list.add(TaskModel.fromJson(jsonData));
      }
      _newTaskList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage);
    }
    _getNewTaskListInPregress = false;
    setState(() {});
  }

  Future<void> _getTaskCountList() async {
    _getTaskCountListInPregress = true;
    setState(() {});
    final NetworkResponse response = await NetworkCaller.getRequest(
      Urls.taskCountUrl,
    );

    if (response.isSuccess) {
      List<TaskCountModel> list = [];
      for (Map<String, dynamic> jsonData in response.body['data']) {
        list.add(TaskCountModel.fromJson(jsonData));
      }
      _taskCountList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage);
    }
    _getTaskCountListInPregress = false;
    setState(() {});
  }
}


