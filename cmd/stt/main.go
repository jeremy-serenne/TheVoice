package main

import (
	"os"

	"github.com/rs/zerolog"
)

type Service struct {
	logger zerolog.Logger
}

func main() {
	s := &Service{logger: zerolog.New(os.Stdout).With().Timestamp().Logger()}

	result, err := s.SpeechToText("samples/recherche-t2-voice.mp3", "models/ggml-medium.en.bin")
	if err != nil {
		s.logger.Err(err).Msg("failed to run command")
		return
	}

	s.logger.Info().Msg(*result)
}
