import 'package:flutter/material.dart';
import 'package:task_manager/data/models/task_model.dart';
import 'package:task_manager/data/services/network_caller.dart';
import 'package:task_manager/data/utils/urls.dart';
import 'package:task_manager/ui/widgets/centered_circular_progress.dart';
import 'package:task_manager/ui/widgets/snack_bar_message.dart';

class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.taskModel,
    required this.refreshList,
  });

  final TaskModel taskModel;
  final VoidCallback refreshList;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _changeStatusInProgress = false;
  bool _deleteTaskInProgress = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      child: ListTile(
        tileColor: Colors.white,
        title: Text(widget.taskModel.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.taskModel.description,
              style: TextStyle(color: Colors.grey),
            ),
            Text(widget.taskModel.createdDate),
            const SizedBox(height: 8),
            Row(
              children: [
                Chip(
                  label: Text(
                    widget.taskModel.status,
                    style: TextStyle(color: Colors.white),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  backgroundColor: _getTaskStatusColor(widget.taskModel.status),
                  labelPadding: EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 0,
                  ),
                ),
                Spacer(),
                IconButton(
                  onPressed: () {
                    _showChangeStatusDialog();
                  },
                  icon: Icon(Icons.edit, color: Colors.grey),
                ),
                Visibility(
                  visible: _changeStatusInProgress == false,
                  replacement: CenteredCircularProgress(),
                  child: Visibility(
                    visible: _deleteTaskInProgress == false,
                    replacement: CenteredCircularProgress(),
                    child: IconButton(
                      onPressed: () {
                        // _deleteTask();
                        _showDeleteTaskDialog();
                      },
                      icon: Icon(Icons.delete, color: Colors.redAccent),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showChangeStatusDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text('Change Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('New'),
                trailing: _isCurrentStatus('New') ? Icon(Icons.done) : null,
                onTap: () {
                  _onTapChangeTaskTile('New');
                },
              ),
              ListTile(
                title: Text('Progress'),
                trailing: _isCurrentStatus('Progress')
                    ? Icon(Icons.done)
                    : null,
                onTap: () {
                  _onTapChangeTaskTile('Progress');
                },
              ),
              ListTile(
                title: Text('Completed'),
                trailing: _isCurrentStatus('Completed')
                    ? Icon(Icons.done)
                    : null,
                onTap: () {
                  _onTapChangeTaskTile('Completed');
                },
              ),
              ListTile(
                title: Text('Cancelled'),
                trailing: _isCurrentStatus('Cancelled')
                    ? Icon(Icons.done)
                    : null,
                onTap: () {
                  _onTapChangeTaskTile('Cancelled');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _onTapChangeTaskTile(String status) {
    if (_isCurrentStatus(status)) return;
    Navigator.pop(context);
    _changeStatus(status);
  }

  bool _isCurrentStatus(String status) {
    return widget.taskModel.status == status;
  }

  Future<void> _changeStatus(String status) async {
    _changeStatusInProgress = true;
    setState(() {});
    final NetworkResponse response = await NetworkCaller.getRequest(
      Urls.chageTaskStatusUrl(widget.taskModel.id, status),
    );
    if (response.isSuccess) {
      _changeStatusInProgress = false;
      widget.refreshList();
      setState(() {});
    } else {
      _changeStatusInProgress = false;
      showSnackBarMessage(context, response.errorMessage);
    }
  }

  void _showDeleteTaskDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: const Text('Are you sure you want to delete this task?'),
          actions: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                _deleteTaskInProgress
                    ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CenteredCircularProgress(),
                )
                    : FilledButton(
                  onPressed: () {
                    Navigator.pop(context); // close dialog first
                    _deleteTask();
                  },
                  child: const Text('Yes, Delete!'),
                ),
                const SizedBox(height: 8), // Add spacing between buttons
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteTask() async {
    _deleteTaskInProgress = true;
    setState(() {});
    final NetworkResponse response = await NetworkCaller.getRequest(
      Urls.deleteTaskUrl(widget.taskModel.id),
    );

    _deleteTaskInProgress = false;
    if (response.isSuccess) {
      widget.refreshList();
    } else {
      showSnackBarMessage(context, response.errorMessage);
    }
    setState(() {});
  }

  Color _getTaskStatusColor(String status) {
    switch (status) {
      case 'New':
        return Colors.blue;
      case 'Progress':
        return Colors.amber;
      case 'Cancelled':
        return Colors.red;
      case 'Completed':
        return Colors.grey;
      default:
        return Colors.pink;
    }
  }
}
