package main

// #cgo LDFLAGS: -l libvosk.so
// #include <vosk_api.h>
import (
	"C"

	"encoding/json"
	"flag"
	"fmt"
	vosk "github.com/alphacep/vosk-api/go"
	"github.com/rs/zerolog"
	"io"
	"os"
)

type Service struct {
	logger zerolog.Logger
}

func (s *Service) VoiceToText(filepath string, modelPath string) (*string, error) {
	flag.StringVar(&filepath, "f", "", "file to transcribe")
	flag.Parse()

	vosk.GPUInit()

	model, err := vosk.NewModel(modelPath)
	if err != nil {
		return nil, fmt.Errorf("failed to load model: %w", err)
	}

	sampleRate := 16000.0
	rec, err := vosk.NewRecognizer(model, sampleRate)
	if err != nil {
		return nil, fmt.Errorf("failed to create recognizer: %w", err)
	}
	rec.SetWords(1)

	file, err := os.Open(filepath)
	if err != nil {
		return nil, fmt.Errorf("failed to create recognizer: %w", err)
	}
	defer func(file *os.File) {
		err = file.Close()
		if err != nil {
			s.logger.Err(err).Msg("failed to close file")
		}
	}(file)

	buf := make([]byte, 4096)

	for {
		_, err = file.Read(buf)
		if err != nil {
			if err != io.EOF {
				return nil, fmt.Errorf("failed to read file: %w", err)
			}

			break
		}

		if rec.AcceptWaveform(buf) != 0 {
			fmt.Println(rec.Result())
		}
	}

	var res map[string]interface{}
	err = json.Unmarshal([]byte(rec.FinalResult()), &res)
	if err != nil {
		return nil, fmt.Errorf("failed to unmarshal result: %w", err)
	}
	fmt.Println(res["text"])

	return ptr("result to change"), nil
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

func ptr(s string) *string {
	return &s
}
