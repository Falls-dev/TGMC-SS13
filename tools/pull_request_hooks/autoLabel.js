import * as autoLabelConfig from './autoLabelConfig.js';

function keyword_to_cl_label() {
	const keyword_to_cl_label = Object.create(null);
	for (let label in autoLabelConfig.changelog_labels) {
		for (let keyword of autoLabelConfig.changelog_labels[label].keywords) {
			keyword_to_cl_label[keyword] = label;
		}
	}
	return keyword_to_cl_label;
}

// Checks the body (primarily the changelog) for labels to add
function check_body_for_labels(body) {
	const labels_to_add = [];

	// if the body contains a github "fixes #1234" line, add the Fix tag
	const fix_regex = /(fix[des]*|resolve[sd]*)\s*#\d+/gmi;
	if (fix_regex.test(body)) {
		labels_to_add.push('Fix');
	}

	const keywords = keyword_to_cl_label();

	let found_cl = false;
	for (const rawLine of body.split('\n')) {
		const line = rawLine.trim();
		if(line.startsWith(':cl:')) {
			found_cl = true;
			continue;
		} else if(line.startsWith('/:cl:')) {
			break;
		} else if(!found_cl) {
			continue;
		}
		// see if the first segment of the line is one of the keywords
		const separator = line.indexOf(':');
		const found_label = separator < 0 ? undefined : keywords[line.slice(0, separator).trim().toLowerCase()];
		if (found_label) {
			// don't add a billion tags if they forgot to clear all the default ones
			const line_text = line.slice(separator + 1).trim();
			const cl_label = autoLabelConfig.changelog_labels[found_label];
			if (line_text !== cl_label.default_text && line_text !== cl_label.alt_default_text) {
				labels_to_add.push(found_label);
			}
		}
	}
	return labels_to_add;
}

// Checks the title for labels to add
function check_title_for_labels(title) {
	const labels_to_add = [];
	const title_lower = title.toLowerCase();
	for (let label in autoLabelConfig.title_labels) {
		let found = false;
		for (let keyword of autoLabelConfig.title_labels[label].keywords) {
			if (title_lower.includes(keyword)) {
				found = true;
				break;
			}
		}
		if (found) {
			labels_to_add.push(label);
		}
	}
	return labels_to_add;
}

// Use the authenticated GitHub API and compare the actual file paths.
async function check_files_for_labels({ github, context, pullNumber }) {
	const labels_to_add = [];
	const labels_to_remove = [];
	const files = await github.paginate(github.rest.pulls.listFiles, {
		...context.repo,
		pull_number: pullNumber,
		per_page: 100,
	});
	const filenames = files.flatMap(file => [file.filename, file.previous_filename].filter(Boolean));
	for (const [label, { filepaths, add_only }] of Object.entries(autoLabelConfig.file_labels)) {
		const found = filenames.some(filename => filepaths.some(path => filename === path || filename.startsWith(`${path}/`)));
		if (found) labels_to_add.push(label);
		else if (!add_only) labels_to_remove.push(label);
	}
	return { labels_to_add, labels_to_remove };
}

export async function get_updated_label_set({ github, context }) {
	const {
		action,
		pull_request,
	} = context.payload;
	const {
		body = '',
		labels = [],
		mergeable,
		title = '',
	} = pull_request;

	let updated_labels = new Set();
	for (let label of labels) {
		updated_labels.add(label.name);
	}

	// diff is always checked
	if (pull_request.number) {
		const diff_tags = await check_files_for_labels({ github, context, pullNumber: pull_request.number });
		for (let label of diff_tags.labels_to_add) {
			updated_labels.add(label);
		}
		for (let label of diff_tags.labels_to_remove) {
			updated_labels.delete(label);
		}
	}
	// body and title are only checked on open, not on sync
	if(action === 'opened') {
		if(title) {
			for (let label of check_title_for_labels(title)) {
				updated_labels.add(label);
			}
		}
		if (body) {
			for (let label of check_body_for_labels(body)) {
				updated_labels.add(label);
			}
		}
	}

	// this is always removed on updates
	updated_labels.delete('Test Merge Candidate');

	// update merge conflict label
	let mergeStatus = mergeable;
	// null means it was not reported yet
	// it is not normally included in the payload - a "get" is needed
	if(mergeable == null){
		try {
			let response = await github.rest.pulls.get({
				owner: context.repo.owner,
				repo: context.repo.repo,
				pull_number: pull_request.number,
			});
			// failed to find? still processing? try again in a few seconds
			if(response.data.mergeable === null){
				console.log("Awaiting GitHub response for merge status...")
				await new Promise(r => setTimeout(r, 10000));
				response = await github.rest.pulls.get({
					owner: context.repo.owner,
					repo: context.repo.repo,
					pull_number: pull_request.number,
				});
				if(response.data.mergeable === null){
					throw new Error("Merge status not available");
				}
			}

			mergeStatus = response.data.mergeable;
		} catch (e) {
			console.error(e);
		}
	}
	if(mergeStatus === false){
		updated_labels.add('Merge Conflict');
	} else if (mergeStatus === true) {
		updated_labels.delete('Merge Conflict');
	}

	// return the labels to the action, which will apply it
	return [...updated_labels];
}
