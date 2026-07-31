import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'smart_resept_event.dart';
part 'smart_resept_state.dart';

class SmartReseptBloc extends Bloc<SmartReseptEvent, SmartReseptState> {
  SmartReseptBloc() : super(SmartReseptInitial()) {
    on<SmartReseptEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
