package main

import (
	"github.com/rs/zerolog"
	"os"
)

type Service struct {
	logger zerolog.Logger
}

func main() {
	s := &Service{logger: zerolog.New(os.Stdout).With().Timestamp().Logger()}

	result, err := s.VoiceToText("../assets/recherche-t2-voice.mp3", "../models/vosk-model-spk-0.4")
	if err != nil {
		s.logger.Error().Err(err).Msg("failed to run command")
		return
	}

	s.logger.Info().Msg(*result)
}
