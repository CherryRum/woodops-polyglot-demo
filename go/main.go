package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
	"runtime"
	"strings"
	"time"
)

func main() {
	data, err := os.ReadFile("COMMIT")
	if err != nil {
		log.Fatal(err)
	}
	commit := strings.TrimSpace(string(data))
	port := os.Getenv("PORT")
	if port == "" {
		port = "18402"
	}
	endpoint := &http.Server{
		Addr:              "127.0.0.1:" + port,
		ReadHeaderTimeout: 5 * time.Second,
		WriteTimeout:      5 * time.Second,
		IdleTimeout:       10 * time.Second,
		Handler: http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			if r.Method != http.MethodGet {
				w.WriteHeader(http.StatusMethodNotAllowed)
				return
			}
			if r.URL.Path != "/" && r.URL.Path != "/health" && r.URL.Path != "/healthz" {
				http.NotFound(w, r)
				return
			}
			w.Header().Set("Content-Type", "application/json")
			_ = json.NewEncoder(w).Encode(map[string]string{
				"status": "ok", "language": "go", "release": "B", "commit": commit, "runtime": runtime.Version(),
			})
		}),
	}
	log.Printf("go %s listening on %s", commit, endpoint.Addr)
	log.Fatal(endpoint.ListenAndServe())
}
