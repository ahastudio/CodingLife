package timer

import (
	"context"
	"time"
)

type Emitter func(event string, data ...any)

type Service struct {
	*Timer
	emit     Emitter
	interval time.Duration
	last     *TimerState
}

func NewService(now func() time.Time, emit Emitter, interval time.Duration) *Service {
	return &Service{Timer: NewTimer(now), emit: emit, interval: interval}
}

func (s *Service) Run(ctx context.Context) {
	ticker := time.NewTicker(s.interval)
	defer ticker.Stop()
	for {
		select {
		case <-ctx.Done():
			return
		case <-ticker.C:
			s.publish()
		}
	}
}

func (s *Service) publish() {
	if s.takeExpired() {
		s.emit("finished")
	}

	state := s.State()
	if s.last == nil || *s.last != state {
		s.emit("tick", state)
		s.last = &state
	}
}
