// Command overlay applies an OpenAPI overlay to a spec.
package main

import (
	"flag"
	"log"
	"os"

	"github.com/speakeasy-api/openapi-overlay/pkg/overlay"
	"gopkg.in/yaml.v3"
)

func main() {
	spec := flag.String("spec", "", "OpenAPI spec file")
	over := flag.String("overlay", "", "Overlay file")
	flag.Parse()

	if *spec == "" || *over == "" {
		flag.Usage()
		os.Exit(1)
	}

	o, err := overlay.Parse(*over)
	if err != nil {
		log.Fatal(err)
	}

	specBytes, err := os.ReadFile(*spec)
	if err != nil {
		log.Fatal(err)
	}

	var root yaml.Node
	if err := yaml.Unmarshal(specBytes, &root); err != nil {
		log.Fatal(err)
	}

	if err := o.ApplyTo(&root); err != nil {
		log.Fatal(err)
	}

	enc := yaml.NewEncoder(os.Stdout)
	enc.SetIndent(2)
	if err := enc.Encode(&root); err != nil {
		log.Fatal(err)
	}
}
