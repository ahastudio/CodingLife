package timer

import (
	"context"
	"sync"
	"testing"
	"time"
)

type event struct {
	name string
	data any
}

type recorder struct {
	mu     sync.Mutex
	events []event
}

func (r *recorder) emit(name string, data ...any) {
	r.mu.Lock()
	defer r.mu.Unlock()
	var d any
	if len(data) > 0 {
		d = data[0]
	}
	r.events = append(r.events, event{name, d})
}

func (r *recorder) count(name string) int {
	r.mu.Lock()
	defer r.mu.Unlock()
	n := 0
	for _, e := range r.events {
		if e.name == name {
			n++
		}
	}
	return n
}

func (r *recorder) names() []string {
	r.mu.Lock()
	defer r.mu.Unlock()
	names := make([]string, len(r.events))
	for i, e := range r.events {
		names[i] = e.name
	}

	return names
}

func waitFor(t *testing.T, cond func() bool) {
	t.Helper()
	deadline := time.Now().Add(2 * time.Second)
	for !cond() {
		if time.Now().After(deadline) {
			t.Fatal("timed out")
		}
		time.Sleep(time.Millisecond)
	}
}

func TestServiceCountdownAcceptance(t *testing.T) {
	clock := &fakeClock{t: time.Unix(0, 0)}
	rec := &recorder{}
	svc := NewService(clock.now, rec.emit, time.Millisecond)
	ctx, cancel := context.WithCancel(context.Background())
	done := make(chan struct{})
	go func() { svc.Run(ctx); close(done) }()

	svc.Set(5)
	svc.Start()
	waitFor(t, func() bool { return rec.count("tick") > 0 })
	clock.advance(10 * time.Second)
	waitFor(t, func() bool { return rec.count("finished") == 1 })
	cancel()
	<-done

	if s := svc.State(); s.Remaining != 0 || s.Running {
		t.Fatalf("got %+v", s)
	}
}

func TestServiceControls(t *testing.T) {
	clock := &fakeClock{t: time.Unix(0, 0)}
	svc := NewService(clock.now, (&recorder{}).emit, time.Hour)
	svc.Set(60)
	svc.Start()
	clock.advance(20 * time.Second)
	svc.Pause()
	if s := svc.State(); s.Remaining != 40 || s.Running {
		t.Fatalf("got %+v", s)
	}
	svc.Reset()
	if s := svc.State(); s.Remaining != 0 {
		t.Fatalf("got %+v", s)
	}
}

func newPublisher() (*Service, *fakeClock, *recorder) {
	clock := &fakeClock{t: time.Unix(0, 0)}
	rec := &recorder{}

	return NewService(clock.now, rec.emit, time.Hour), clock, rec
}

func TestPublishSkipsUnchangedState(t *testing.T) {
	svc, _, rec := newPublisher()

	for range 5 {
		svc.publish()
	}

	if got := rec.count("tick"); got != 1 {
		t.Fatalf("idle ticks = %d, want 1", got)
	}
}

func TestPublishEmitsEveryChangeWhileRunning(t *testing.T) {
	svc, clock, rec := newPublisher()
	svc.Set(60)
	svc.Start()

	for range 3 {
		svc.publish()
		clock.advance(time.Second)
	}

	if got := rec.count("tick"); got != 3 {
		t.Fatalf("running ticks = %d, want 3", got)
	}
}

func TestPublishEmitsWhenStateChangesWhileIdle(t *testing.T) {
	svc, _, rec := newPublisher()
	svc.publish()

	svc.Set(30)
	svc.publish()
	svc.publish()

	if got := rec.count("tick"); got != 2 {
		t.Fatalf("ticks = %d, want 2", got)
	}
}

func finishRunning(svc *Service, clock *fakeClock) {
	svc.Set(5)
	svc.Start()
	svc.publish()
	clock.advance(10 * time.Second)
}

func TestPublishEmitsFinishedOnlyOnce(t *testing.T) {
	svc, clock, rec := newPublisher()
	finishRunning(svc, clock)

	svc.publish()
	svc.publish()
	svc.publish()

	if got := rec.count("finished"); got != 1 {
		t.Fatalf("finished events = %d, want 1", got)
	}
}

func TestPublishEmitsFinishedBeforeFinalTick(t *testing.T) {
	svc, clock, rec := newPublisher()
	finishRunning(svc, clock)

	svc.publish()

	names := rec.names()
	if len(names) < 2 || names[len(names)-2] != "finished" {
		t.Fatalf("event order = %v, want finished before the last tick", names)
	}
}

func TestPublishDoesNotEmitFinishedWhenPaused(t *testing.T) {
	svc, clock, rec := newPublisher()
	svc.Set(60)
	svc.Start()
	svc.publish()
	clock.advance(5 * time.Second)
	svc.Pause()

	svc.publish()

	if got := rec.count("finished"); got != 0 {
		t.Fatalf("finished events = %d, want 0", got)
	}
}
