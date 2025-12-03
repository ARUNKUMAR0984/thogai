import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thogai/features/onboarding/bloc/onboadring_event.dart';
import '../../../core/utils/preference_helper.dart';

import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(OnboardingState(currentPage: 0, isLastPage: false)) {
    on<PageChanged>((event, emit) {
      emit(state.copyWith(
        currentPage: event.pageIndex,
        isLastPage: event.pageIndex == 2, // last page index
      ));
    });

    on<OnboardingFinished>((event, emit) async {
      await PreferencesHelper.setOnboardingSeen(true);
    });
  }
}
