package uploader_test

import (
	"bytes"
	"context"
	"log"
	"net/http"
	"strings"
	"testing"

	"github.com/gphotosuploader/google-photos-api-client-go/v3/mocks"
	"github.com/gphotosuploader/google-photos-api-client-go/v3/uploader"
)

func TestResumableUploaderDoesNotLogDuplicateFileClose(t *testing.T) {
	srv := mocks.NewMockedGooglePhotosService()
	defer srv.Close()

	u, err := uploader.NewResumableUploader(http.DefaultClient)
	if err != nil {
		t.Fatal(err)
	}
	u.BaseURL = srv.URL() + "/v1/uploads"
	u.Store = NewMockStore()

	var logs bytes.Buffer
	oldWriter := log.Writer()
	log.SetOutput(&logs)
	defer log.SetOutput(oldWriter)

	token, err := u.UploadFile(context.Background(), "testdata/upload-success")
	if err != nil {
		t.Fatal(err)
	}
	if token != mocks.UploadToken {
		t.Fatalf("upload token = %q; want %q", token, mocks.UploadToken)
	}
	if strings.Contains(logs.String(), "Error while closing resource") {
		t.Errorf("successful upload logged a close error: %s", logs.String())
	}
}
