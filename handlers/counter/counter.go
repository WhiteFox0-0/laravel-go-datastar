package counter

import (
	"fmt"
	"log"
	"net/http"

	"github.com/starfederation/datastar-go/datastar"
)

type signals struct {
	Count int `json:"count"`
}

func Increment(w http.ResponseWriter, r *http.Request) {
	var state signals
	if err := datastar.ReadSignals(r, &state); err != nil {
		http.Error(w, "Invalid Datastar signals", http.StatusBadRequest)
		return
	}

	sse := datastar.NewSSE(w, r)
	if err := sse.PatchElements(fmt.Sprintf(`<output id="count">%d</output>`, state.Count+1)); err != nil {
		log.Printf("failed to patch Datastar counter: %v", err)
	}
}
