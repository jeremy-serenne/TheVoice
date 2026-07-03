package main

import (
	"github.com/ggerganov/whisper.cpp/bindings/go/pkg/whisper"
)

func (s *Service) SpeechToText(filepath string, modelPath string) (*string, error) {
	var samples []float32 // Samples to process

	// Load the model
	model, err := whisper.New(modelPath)
	if err != nil {
		return nil, err
	}
	defer model.Close()

	// Process samples
	context, err := model.NewContext()
	if err != nil {
		return nil, err
	}
	if err := context.Process(samples, nil, nil, nil); err != nil {
		return nil, err
	}

	// Print out the results
	for {
		segment, err := context.NextSegment()
		if err != nil {
			break
		}
		s.logger.Info().Msgf("[%6s->%6s] %s\n", segment.Start, segment.End, segment.Text)
	}
	return nil, nil
}
