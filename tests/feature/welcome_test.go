package feature_test

import (
	"testing"

	laravel "go.laravel.com"

	"app/tests"
)

func TestTheWelcomePageRenders(t *testing.T) {
	client := tests.New(t)

	client.Get("/").
		AssertOK().
		AssertViewIs("welcome").
		AssertViewHas("LaravelVersion", laravel.Version).
		AssertSee("Laravel Go").
		AssertSee("data-signals").
		AssertSee("data-on:click").
		AssertSee(`src="/vendor/datastar.js"`)
}

func TestTheCounterEndpointPatchesDatastarElements(t *testing.T) {
	client := tests.New(t)

	client.Get("/counter?datastar=%7B%22count%22%3A4%7D").
		AssertOK().
		AssertHeader("Content-Type", "text/event-stream").
		AssertSee("event: datastar-patch-elements").
		AssertSee(`data: elements <output id="count">5</output>`)
}
