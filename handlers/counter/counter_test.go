package counter

import (
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
)

func TestIncrementPatchesDatastarCounter(t *testing.T) {
	request := httptest.NewRequest(http.MethodGet, "/counter?datastar=%7B%22count%22%3A4%7D", nil)
	response := httptest.NewRecorder()

	Increment(response, request)

	if response.Code != http.StatusOK {
		t.Fatalf("status = %d, want %d", response.Code, http.StatusOK)
	}
	if response.Header().Get("Content-Type") != "text/event-stream" {
		t.Fatalf("content type = %q, want text/event-stream", response.Header().Get("Content-Type"))
	}
	if !strings.Contains(response.Body.String(), `data: elements <output id="count">5</output>`) {
		t.Fatalf("response body does not contain the incremented counter: %s", response.Body.String())
	}
}
