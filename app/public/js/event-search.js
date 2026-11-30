(($) => {
    if (!$) return;

    const $searchForm = $('#event-search');
    const $queryInput = $('#event-query');
    const $searchStatus = $('#event-search-status');
    const $results = $('#event-results');
    const $rows = $results.find('tbody');

    let pendingSearch;
    let activeRequest;

    async function searchEvents() {
        const request = new AbortController();
        activeRequest = request;
        const query = $queryInput.val().trim();
        const params = new URLSearchParams({ url: 'events/search', q: query });
        $searchStatus.text('Searching...');
        $results.attr('aria-busy', 'true');

        try {
            const response = await fetch(`index.php?${params}`, { signal: request.signal });
            if (response.status === 401) {
                throw new Error('Sign in again to search events.');
            }
            if (!response.ok) {
                throw new Error('Search is unavailable. Try again.');
            }

            const data = await response.json();
            if (request.signal.aborted) return;

            // The server renders the same escaped row template as the initial list.
            $rows.html(data.rows);
            $results.prop('hidden', data.count === 0);
            $searchStatus.text(data.count === 0
                ? (query ? 'No matching events.' : 'No events yet.')
                : `${data.count} ${data.count === 1 ? 'event' : 'events'} found.`);
        } catch (error) {
            if (!request.signal.aborted) {
                $searchStatus.text(error instanceof TypeError || error instanceof SyntaxError
                    ? 'Search is unavailable. Try again.'
                    : error.message);
            }
        } finally {
            if (activeRequest === request) {
                $results.removeAttr('aria-busy');
            }
        }
    }

    function cancelSearch() {
        clearTimeout(pendingSearch);
        activeRequest?.abort();
    }

    $queryInput.on('input', () => {
        cancelSearch();
        pendingSearch = setTimeout(searchEvents, 250);
    });

    $searchForm.on('submit', (event) => {
        event.preventDefault();
        cancelSearch();
        searchEvents();
    });
})(window.jQuery);
