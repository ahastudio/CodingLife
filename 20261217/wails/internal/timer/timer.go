package timer

import (
	"math"
	"sync"
	"time"
)

const maxSeconds = 3600.0

type TimerState struct {
	Remaining float64 `json:"remaining"`
	Running   bool    `json:"running"`
}

type Timer struct {
	mu        sync.Mutex
	now       func() time.Time
	remaining time.Duration
	endAt     time.Time
	running   bool
	expired   bool
}

func NewTimer(now func() time.Time) *Timer {
	return &Timer{now: now}
}

func (t *Timer) State() TimerState {
	t.mu.Lock()
	defer t.mu.Unlock()
	t.settle()
	return TimerState{t.remaining.Seconds(), t.running}
}

func (t *Timer) Set(seconds float64) {
	t.mu.Lock()
	defer t.mu.Unlock()
	if math.IsNaN(seconds) {
		seconds = 0
	}
	seconds = min(max(seconds, 0), maxSeconds)
	t.remaining = time.Duration(seconds * float64(time.Second))
	t.running = false
	t.expired = false
}

func (t *Timer) Start() {
	t.mu.Lock()
	defer t.mu.Unlock()
	if t.running || t.remaining <= 0 {
		return
	}
	t.running = true
	t.endAt = t.now().Add(t.remaining)
}

func (t *Timer) Pause() {
	t.mu.Lock()
	defer t.mu.Unlock()
	t.settle()
	t.running = false
}

func (t *Timer) Reset() {
	t.Set(0)
}

func (t *Timer) settle() {
	if !t.running {
		return
	}
	t.remaining = max(t.endAt.Sub(t.now()), 0)
	t.running = t.remaining > 0
	t.expired = t.expired || !t.running
}

// takeExpired reports whether the clock ran the timer down to zero since the
// last call. Pausing, resetting, or setting a new time is not an expiry.
func (t *Timer) takeExpired() bool {
	t.mu.Lock()
	defer t.mu.Unlock()
	t.settle()
	expired := t.expired
	t.expired = false

	return expired
}
