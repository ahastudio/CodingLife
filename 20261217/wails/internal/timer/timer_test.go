package timer

import (
	"math"
	"sync"
	"testing"
	"time"
)

type fakeClock struct {
	mu sync.Mutex
	t  time.Time
}

func (c *fakeClock) now() time.Time {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.t
}

func (c *fakeClock) advance(d time.Duration) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.t = c.t.Add(d)
}

func newTestTimer() (*Timer, *fakeClock) {
	c := &fakeClock{t: time.Unix(0, 0)}
	return NewTimer(c.now), c
}

func TestSetClampsToDial(t *testing.T) {
	timer, _ := newTestTimer()
	timer.Set(99999)
	if got := timer.State().Remaining; got != maxSeconds {
		t.Fatalf("got %v", got)
	}
	timer.Set(-5)
	if got := timer.State().Remaining; got != 0 {
		t.Fatalf("got %v", got)
	}
}

func TestStartCountsDown(t *testing.T) {
	timer, clock := newTestTimer()
	timer.Set(60)
	timer.Start()
	clock.advance(15 * time.Second)
	s := timer.State()
	if s.Remaining != 45 || !s.Running {
		t.Fatalf("got %+v", s)
	}
}

func TestStartWithoutTimeDoesNothing(t *testing.T) {
	timer, _ := newTestTimer()
	timer.Start()
	if timer.State().Running {
		t.Fatal("should not run")
	}
}

func TestPauseFreezesRemaining(t *testing.T) {
	timer, clock := newTestTimer()
	timer.Set(60)
	timer.Start()
	clock.advance(10 * time.Second)
	timer.Pause()
	clock.advance(30 * time.Second)
	s := timer.State()
	if s.Remaining != 50 || s.Running {
		t.Fatalf("got %+v", s)
	}
}

func TestFinishStopsAtZero(t *testing.T) {
	timer, clock := newTestTimer()
	timer.Set(5)
	timer.Start()
	clock.advance(10 * time.Second)
	s := timer.State()
	if s.Remaining != 0 || s.Running {
		t.Fatalf("got %+v", s)
	}
}

func TestResetClears(t *testing.T) {
	timer, _ := newTestTimer()
	timer.Set(60)
	timer.Start()
	timer.Reset()
	s := timer.State()
	if s.Remaining != 0 || s.Running {
		t.Fatalf("got %+v", s)
	}
}

func TestSetClampsNonFiniteInput(t *testing.T) {
	tests := []struct {
		name    string
		seconds float64
		want    float64
	}{
		{"NaN", math.NaN(), 0},
		{"positive infinity", math.Inf(1), maxSeconds},
		{"negative infinity", math.Inf(-1), 0},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			timer := NewTimer(time.Now)

			timer.Set(tt.seconds)

			if got := timer.State().Remaining; got != tt.want {
				t.Fatalf("Set(%v) remaining = %v, want %v", tt.seconds, got, tt.want)
			}
		})
	}
}

func TestExpiryIsReportedOnceWhenClockReachesEnd(t *testing.T) {
	timer, clock := newTestTimer()
	timer.Set(5)
	timer.Start()
	clock.advance(10 * time.Second)
	timer.State()

	if !timer.takeExpired() {
		t.Fatal("expected expiry to be reported")
	}
	if timer.takeExpired() {
		t.Fatal("expiry must be reported only once")
	}
}

func TestExpiryIsNotReportedWhenStoppedByUser(t *testing.T) {
	stops := map[string]func(*Timer){
		"pause": (*Timer).Pause,
		"reset": (*Timer).Reset,
		"set":   func(timer *Timer) { timer.Set(30) },
	}

	for name, stop := range stops {
		t.Run(name, func(t *testing.T) {
			timer, clock := newTestTimer()
			timer.Set(60)
			timer.Start()
			clock.advance(time.Second)

			stop(timer)

			if timer.takeExpired() {
				t.Fatal("stopping must not count as expiry")
			}
		})
	}
}

func TestExpiryIsNotReportedBeforeTheEnd(t *testing.T) {
	timer, clock := newTestTimer()
	timer.Set(60)
	timer.Start()
	clock.advance(30 * time.Second)
	timer.State()

	if timer.takeExpired() {
		t.Fatal("timer has not reached the end yet")
	}
}

func TestSetStopsARunningTimer(t *testing.T) {
	timer, clock := newTestTimer()
	timer.Set(60)
	timer.Start()
	clock.advance(10 * time.Second)

	timer.Set(30)

	if s := timer.State(); s.Running || s.Remaining != 30 {
		t.Fatalf("got %+v, want stopped at 30", s)
	}
}

func TestStartWhileRunningKeepsTheEndTime(t *testing.T) {
	timer, clock := newTestTimer()
	timer.Set(60)
	timer.Start()
	clock.advance(10 * time.Second)

	timer.Start()

	if got := timer.State().Remaining; got != 50 {
		t.Fatalf("remaining = %v, want 50", got)
	}
}
