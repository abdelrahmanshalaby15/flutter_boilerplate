import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_boilerplate/features/home/presentation/bloc/home_bloc.dart';
import 'package:flutter_boilerplate/features/home/presentation/bloc/home_event.dart';
import 'package:flutter_boilerplate/features/home/presentation/bloc/home_state.dart';
import 'package:flutter_boilerplate/shared/widgets/loading_indicator.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const HomeRequested());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading || state is HomeInitial) {
            return const LoadingIndicator();
          }

          if (state is HomeFailure) {
            return Center(child: Text(state.message));
          }

          if (state is HomeLoaded) {
            final data = state.data;
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(data.subtitle),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      title: const Text('Pending tasks'),
                      trailing: Text('${data.pendingTasks}'),
                    ),
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
