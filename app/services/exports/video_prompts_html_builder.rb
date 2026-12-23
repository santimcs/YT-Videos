# frozen_string_literal: true

require 'cgi'
require 'json'

module Exports
  class VideoPromptsHtmlBuilder
    def self.call(video)
      new(video).call
    end

    def initialize(video)
      @video = video
    end

    def call
      payload_json = escape_json_for_script(JSON.generate(build_payload))
      page_title = CGI.escapeHTML("Prompts · #{@video.title} (#{@video.youtube_video_id})")

      <<~HTML
        <!DOCTYPE html>
        <html lang="en">
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width,initial-scale=1">
          <title>#{page_title}</title>
          <style>
            :root {
              --bg: #f8fafc;
              --surface: #ffffff;
              --subtle: #f1f5f9;
              --border: #e2e8f0;
              --border-strong: #cbd5e1;
              --text: #0f172a;
              --text-secondary: #475569;
              --text-muted: #64748b;
              --primary: #2563eb;
              --primary-dark: #1d4ed8;
              --danger: #dc2626;
              --danger-bg: #fef2f2;
              --success: #15803d;
              --success-bg: #dcfce7;
              --warn-bg: #fef3c7;
              --warn-fg: #92400e;
              --text-badge-bg: #dbeafe;
              --text-badge-fg: #1e40af;
              --image-badge-bg: #f3e8ff;
              --image-badge-fg: #6b21a8;
              --radius: 10px;
              --radius-sm: 6px;
              --shadow: 0 1px 3px rgba(15, 23, 42, 0.08);
            }
            *, *::before, *::after { box-sizing: border-box; }
            html, body {
              margin: 0;
              padding: 0;
              background: var(--bg);
              color: var(--text);
              font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
              font-size: 14px;
              line-height: 1.5;
            }
            a { color: var(--primary); text-decoration: none; }
            a:hover { text-decoration: underline; }
            .container { max-width: 1040px; margin: 0 auto; padding: 24px 20px 64px; }
            .header-card {
              background: var(--surface);
              border: 1px solid var(--border);
              border-radius: var(--radius);
              box-shadow: var(--shadow);
              padding: 20px 24px;
              margin-bottom: 18px;
              display: flex;
              gap: 20px;
              align-items: flex-start;
              flex-wrap: wrap;
            }
            .header-thumb {
              width: 192px;
              aspect-ratio: 16 / 9;
              border-radius: 8px;
              object-fit: cover;
              background: #0f172a;
              flex-shrink: 0;
            }
            .header-info { flex: 1; min-width: 260px; }
            .header-title { margin: 0 0 8px; font-size: 20px; font-weight: 700; line-height: 1.3; }
            .header-meta {
              display: flex;
              flex-wrap: wrap;
              gap: 8px 14px;
              color: var(--text-secondary);
              font-size: 13px;
              margin-bottom: 12px;
            }
            .mono { font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace; font-size: 12.5px; }
            .header-stats { display: flex; flex-wrap: wrap; gap: 8px; }
            .pill {
              display: inline-flex;
              align-items: center;
              gap: 5px;
              padding: 3px 10px;
              border-radius: 999px;
              font-size: 12px;
              font-weight: 600;
              background: var(--subtle);
              color: var(--text-secondary);
              border: 1px solid var(--border);
            }
            .pill-dirty { background: var(--warn-bg); color: var(--warn-fg); border-color: #fde68a; }
            .pill-saved { background: var(--success-bg); color: var(--success); border-color: #bbf7d0; }
            .toolbar {
              background: var(--surface);
              border: 1px solid var(--border);
              border-radius: var(--radius);
              box-shadow: var(--shadow);
              padding: 12px 16px;
              margin-bottom: 18px;
              display: flex;
              flex-wrap: wrap;
              gap: 10px;
              align-items: center;
              position: sticky;
              top: 10px;
              z-index: 20;
            }
            .search-input {
              flex: 1;
              min-width: 200px;
              padding: 7px 12px;
              border: 1px solid var(--border-strong);
              border-radius: var(--radius-sm);
              font-size: 13.5px;
              outline: none;
            }
            .search-input:focus { border-color: var(--primary); box-shadow: 0 0 0 2px rgba(37, 99, 235, 0.14); }
            .filter-select {
              padding: 7px 10px;
              border: 1px solid var(--border-strong);
              border-radius: var(--radius-sm);
              font-size: 13.5px;
              background: #fff;
            }
            .btn {
              display: inline-flex;
              align-items: center;
              justify-content: center;
              gap: 6px;
              padding: 7px 13px;
              border-radius: var(--radius-sm);
              border: 1px solid var(--border-strong);
              background: var(--surface);
              color: var(--text);
              font-size: 13px;
              font-weight: 600;
              cursor: pointer;
              white-space: nowrap;
              text-decoration: none;
            }
            .btn:hover { background: var(--subtle); text-decoration: none; }
            .btn:disabled { opacity: 0.45; cursor: not-allowed; }
            .btn-primary { background: var(--primary); border-color: var(--primary); color: #fff; }
            .btn-primary:hover { background: var(--primary-dark); }
            .btn-success { background: #16a34a; border-color: #16a34a; color: #fff; }
            .btn-success:hover { background: #15803d; }
            .btn-danger { color: var(--danger); border-color: #fecaca; background: #fff; }
            .btn-danger:hover { background: var(--danger-bg); }
            .btn-xs { padding: 4px 8px; font-size: 12px; }
            .prompt-list { display: flex; flex-direction: column; gap: 14px; }
            .prompt-card {
              background: var(--surface);
              border: 1px solid var(--border);
              border-left: 4px solid var(--primary);
              border-radius: var(--radius);
              box-shadow: var(--shadow);
              padding: 16px 18px;
            }
            .prompt-card.type-image { border-left-color: #7c3aed; }
            .prompt-card-header {
              display: flex;
              align-items: flex-start;
              justify-content: space-between;
              gap: 12px;
              flex-wrap: wrap;
              margin-bottom: 10px;
            }
            .prompt-title-group {
              display: flex;
              align-items: center;
              flex-wrap: wrap;
              gap: 8px;
              font-weight: 700;
              font-size: 15px;
            }
            .badge {
              display: inline-flex;
              align-items: center;
              padding: 2px 8px;
              border-radius: 999px;
              font-size: 11px;
              font-weight: 700;
              text-transform: uppercase;
              letter-spacing: 0.03em;
            }
            .badge-text { background: var(--text-badge-bg); color: var(--text-badge-fg); }
            .badge-image { background: var(--image-badge-bg); color: var(--image-badge-fg); }
            .timestamp-chip {
              display: inline-flex;
              align-items: center;
              padding: 2px 8px;
              border-radius: 999px;
              font-size: 12px;
              font-weight: 600;
              background: #eff6ff;
              color: var(--primary);
              border: 1px solid #bfdbfe;
            }
            .card-actions { display: flex; flex-wrap: wrap; gap: 6px; }
            .prompt-content {
              margin: 0 0 10px;
              padding: 12px 14px;
              border-radius: var(--radius-sm);
              background: #0f172a;
              color: #e2e8f0;
              font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
              font-size: 13px;
              line-height: 1.55;
              white-space: pre-wrap;
              word-break: break-word;
              overflow-x: auto;
            }
            .prompt-prose {
              margin: 0 0 10px;
              padding: 10px 12px;
              border-radius: var(--radius-sm);
              background: var(--subtle);
              color: var(--text);
              white-space: pre-wrap;
              word-break: break-word;
            }
            .prompt-image-preview {
              display: block;
              max-width: 100%;
              max-height: 360px;
              border-radius: var(--radius-sm);
              border: 1px solid var(--border);
              margin: 0 0 10px;
            }
            .prompt-notes {
              font-size: 13px;
              color: var(--text-secondary);
              background: #fffbeb;
              border: 1px solid #fde68a;
              border-radius: var(--radius-sm);
              padding: 8px 12px;
              white-space: pre-wrap;
              word-break: break-word;
            }
            .empty-state {
              background: var(--surface);
              border: 1px dashed var(--border-strong);
              border-radius: var(--radius);
              padding: 40px 20px;
              text-align: center;
              color: var(--text-secondary);
            }
            .modal-backdrop {
              position: fixed;
              inset: 0;
              background: rgba(15, 23, 42, 0.55);
              display: none;
              align-items: center;
              justify-content: center;
              padding: 20px;
              z-index: 100;
            }
            .modal-backdrop.open { display: flex; }
            .modal {
              width: 100%;
              max-width: 680px;
              max-height: 92vh;
              overflow-y: auto;
              background: var(--surface);
              border-radius: var(--radius);
              box-shadow: 0 20px 50px rgba(15, 23, 42, 0.35);
              padding: 20px 24px;
            }
            .modal-header {
              display: flex;
              align-items: center;
              justify-content: space-between;
              margin-bottom: 16px;
              padding-bottom: 10px;
              border-bottom: 1px solid var(--border);
            }
            .modal-title { margin: 0; font-size: 17px; font-weight: 700; }
            .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
            .form-field { display: flex; flex-direction: column; gap: 5px; }
            .form-field.full { grid-column: 1 / -1; }
            .form-label { font-size: 12.5px; font-weight: 600; color: var(--text-secondary); }
            .input, .select, .textarea {
              width: 100%;
              padding: 8px 11px;
              border: 1px solid var(--border-strong);
              border-radius: var(--radius-sm);
              font: inherit;
              color: var(--text);
              background: #fff;
            }
            .textarea {
              font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
              font-size: 13px;
              resize: vertical;
              min-height: 110px;
            }
            .modal-footer {
              margin-top: 18px;
              padding-top: 12px;
              border-top: 1px solid var(--border);
              display: flex;
              justify-content: flex-end;
              gap: 8px;
            }
            .toast {
              position: fixed;
              bottom: 20px;
              right: 20px;
              background: #0f172a;
              color: #f8fafc;
              padding: 10px 16px;
              border-radius: var(--radius-sm);
              font-size: 13px;
              font-weight: 600;
              box-shadow: 0 10px 25px rgba(15, 23, 42, 0.25);
              display: none;
              z-index: 200;
            }
            .toast.show { display: block; }
            @media (max-width: 640px) {
              .form-grid { grid-template-columns: 1fr; }
              .header-thumb { width: 100%; }
            }
          </style>
        </head>
        <body>
          <div class="container">
            <header class="header-card" id="video-header"></header>

            <div class="toolbar">
              <input type="search" id="search-input" class="search-input" placeholder="Search prompts, content, or notes...">
              <select id="type-filter" class="filter-select" aria-label="Filter by prompt type">
                <option value="">All Types</option>
                <option value="text">Text Prompts</option>
                <option value="image">Image Prompts</option>
              </select>
              <button type="button" class="btn btn-primary" id="btn-add">+ Add Prompt</button>
              <button type="button" class="btn btn-success" id="btn-save-html">Save Updated HTML</button>
              <button type="button" class="btn" id="btn-export-json">Export JSON</button>
              <button type="button" class="btn" id="btn-reset">Reset Draft</button>
            </div>

            <main id="prompt-list" class="prompt-list" aria-live="polite"></main>
          </div>

          <div class="modal-backdrop" id="editor-modal" role="dialog" aria-modal="true" aria-labelledby="modal-title">
            <div class="modal">
              <div class="modal-header">
                <h2 class="modal-title" id="modal-title">Edit Prompt</h2>
                <button type="button" class="btn btn-xs" id="btn-modal-close" aria-label="Close">Close</button>
              </div>
              <form id="prompt-form">
                <input type="hidden" id="edit-index" value="-1">
                <div class="form-grid">
                  <div class="form-field full">
                    <label class="form-label" for="field-title">Title *</label>
                    <input type="text" id="field-title" class="input" required>
                  </div>
                  <div class="form-field">
                    <label class="form-label" for="field-type">Type *</label>
                    <select id="field-type" class="select">
                      <option value="text">Text Prompt</option>
                      <option value="image">Image Prompt</option>
                    </select>
                  </div>
                  <div class="form-field">
                    <label class="form-label" for="field-position">Order #</label>
                    <input type="number" id="field-position" class="input" min="1" step="1" required>
                  </div>
                  <div class="form-field">
                    <label class="form-label" for="field-timestamp">Timestamp (mm:ss or seconds)</label>
                    <input type="text" id="field-timestamp" class="input mono" placeholder="e.g. 1:45 or 105">
                  </div>
                  <div class="form-field">
                    <label class="form-label" for="field-image-url">Image URL (optional)</label>
                    <input type="text" id="field-image-url" class="input" placeholder="https://...">
                  </div>
                  <div class="form-field full">
                    <label class="form-label" for="field-content">Prompt Content</label>
                    <textarea id="field-content" class="textarea" rows="7" placeholder="Enter prompt text..."></textarea>
                  </div>
                  <div class="form-field full">
                    <label class="form-label" for="field-notes">Notes</label>
                    <textarea id="field-notes" class="textarea" rows="3" placeholder="Optional notes or takeaways..."></textarea>
                  </div>
                </div>
                <div class="modal-footer">
                  <button type="button" class="btn" id="btn-cancel-edit">Cancel</button>
                  <button type="submit" class="btn btn-primary">Save Prompt</button>
                </div>
              </form>
            </div>
          </div>

          <div class="toast" id="toast" role="status"></div>

          <script id="prompts-data" type="application/json">#{payload_json}</script>
          <script>
            (function () {
              'use strict';

              var dataEl = document.getElementById('prompts-data');
              var rawJson = dataEl ? dataEl.textContent : '{}';
              var originalPayload = JSON.parse(rawJson || '{}');
              var video = originalPayload.video || {};
              var storageKey = 'yt_prompts_' + (video.youtube_video_id || 'unknown');

              var state = {
                prompts: normalizePrompts(originalPayload.prompts || []),
                dirty: false,
                search: '',
                typeFilter: ''
              };

              var toastTimer = null;

              function clone(obj) {
                return JSON.parse(JSON.stringify(obj));
              }

              function normalizePrompts(list) {
                return list.map(function (p, idx) {
                  return {
                    position: Number(p.position) > 0 ? Number(p.position) : idx + 1,
                    prompt_type: p.prompt_type === 'image' ? 'image' : 'text',
                    title: String(p.title || ('Prompt ' + (idx + 1))),
                    content: p.content == null ? '' : String(p.content),
                    timestamp_seconds: (p.timestamp_seconds === null || p.timestamp_seconds === undefined || p.timestamp_seconds === '') ? null : Number(p.timestamp_seconds),
                    image_url: p.image_url == null ? '' : String(p.image_url),
                    notes: p.notes == null ? '' : String(p.notes)
                  };
                }).sort(function (a, b) {
                  return a.position - b.position;
                });
              }

              function loadDraft() {
                try {
                  var saved = localStorage.getItem(storageKey);
                  if (!saved) return;
                  var parsed = JSON.parse(saved);
                  if (parsed && Array.isArray(parsed.prompts)) {
                    state.prompts = normalizePrompts(parsed.prompts);
                    state.dirty = Boolean(parsed.dirty);
                  }
                } catch (e) {
                  // Ignore localStorage errors
                }
              }

              function saveDraft() {
                try {
                  localStorage.setItem(storageKey, JSON.stringify({
                    prompts: state.prompts,
                    dirty: state.dirty,
                    saved_at: new Date().toISOString()
                  }));
                } catch (e) {
                  // Ignore localStorage errors
                }
              }

              function clearDraft() {
                try {
                  localStorage.removeItem(storageKey);
                } catch (e) {
                  // Ignore localStorage errors
                }
              }

              function showToast(msg) {
                var toast = document.getElementById('toast');
                if (!toast) return;
                toast.textContent = msg;
                toast.classList.add('show');
                if (toastTimer) clearTimeout(toastTimer);
                toastTimer = setTimeout(function () {
                  toast.classList.remove('show');
                }, 2200);
              }

              function escapeHtml(str) {
                return String(str == null ? '' : str)
                  .replace(/&/g, '&amp;')
                  .replace(/</g, '&lt;')
                  .replace(/>/g, '&gt;')
                  .replace(/"/g, '&quot;')
                  .replace(/'/g, '&#39;');
              }

              function formatTimestamp(sec) {
                if (sec === null || sec === undefined || isNaN(sec)) return null;
                sec = Math.max(0, Math.floor(Number(sec)));
                var h = Math.floor(sec / 3600);
                var m = Math.floor((sec % 3600) / 60);
                var s = sec % 60;
                var ss = s < 10 ? '0' + s : '' + s;
                if (h > 0) {
                  var mm = m < 10 ? '0' + m : '' + m;
                  return h + ':' + mm + ':' + ss;
                }
                return m + ':' + ss;
              }

              function parseTimestamp(value) {
                var raw = String(value || '').trim();
                if (!raw) return null;
                if (/^\\d+$/.test(raw)) return parseInt(raw, 10);
                var mmss = raw.match(/^(\\d+):([0-5]?\\d)$/);
                if (mmss) return parseInt(mmss[1], 10) * 60 + parseInt(mmss[2], 10);
                var hhmmss = raw.match(/^(\\d+):([0-5]?\\d):([0-5]?\\d)$/);
                if (hhmmss) return parseInt(hhmmss[1], 10) * 3600 + parseInt(hhmmss[2], 10) * 60 + parseInt(hhmmss[3], 10);
                return undefined;
              }

              function youtubeTimestampUrl(sec) {
                var base = video.url || ('https://www.youtube.com/watch?v=' + (video.youtube_video_id || ''));
                if (sec === null || sec === undefined || isNaN(sec)) return base;
                var sep = base.indexOf('?') >= 0 ? '&' : '?';
                return base + sep + 't=' + Math.floor(sec) + 's';
              }

              function reindexPositions() {
                state.prompts.forEach(function (p, i) {
                  p.position = i + 1;
                });
              }

              function renderHeader() {
                var el = document.getElementById('video-header');
                if (!el) return;
                var textCount = state.prompts.filter(function (p) { return p.prompt_type === 'text'; }).length;
                var imageCount = state.prompts.filter(function (p) { return p.prompt_type === 'image'; }).length;
                var thumbHtml = video.thumbnail_url
                  ? '<a href="' + escapeHtml(video.url || '#') + '" target="_blank" rel="noopener noreferrer"><img class="header-thumb" src="' + escapeHtml(video.thumbnail_url) + '" alt="' + escapeHtml(video.title || '') + '"></a>'
                  : '';
                var statusPill = state.dirty
                  ? '<span class="pill pill-dirty">Unsaved edits (click Save Updated HTML)</span>'
                  : '<span class="pill pill-saved">Synced with embedded HTML</span>';

                el.innerHTML = thumbHtml +
                  '<div class="header-info">' +
                    '<h1 class="header-title">' + escapeHtml(video.title || 'YouTube Video Prompts') + '</h1>' +
                    '<div class="header-meta">' +
                      '<span>' + escapeHtml(video.channel_name || '') + (video.channel_handle ? ' (' + escapeHtml(video.channel_handle) + ')' : '') + '</span>' +
                      (video.category_name ? '<span>Category: <strong>' + escapeHtml(video.category_name) + '</strong></span>' : '') +
                      '<span class="mono">' + escapeHtml(video.youtube_video_id || '') + '</span>' +
                      (video.url ? '<a href="' + escapeHtml(video.url) + '" target="_blank" rel="noopener noreferrer"><strong>Watch on YouTube ↗</strong></a>' : '') +
                    '</div>' +
                    '<div class="header-stats">' +
                      '<span class="pill">' + state.prompts.length + ' total prompts</span>' +
                      '<span class="pill">' + textCount + ' text</span>' +
                      '<span class="pill">' + imageCount + ' image</span>' +
                      statusPill +
                    '</div>' +
                  '</div>';
              }

              function renderPrompts() {
                renderHeader();
                var listEl = document.getElementById('prompt-list');
                if (!listEl) return;

                var q = state.search.trim().toLowerCase();
                var t = state.typeFilter;
                var indexed = state.prompts.map(function (p, i) { return { prompt: p, index: i }; });
                var filtered = indexed.filter(function (entry) {
                  var p = entry.prompt;
                  if (t && p.prompt_type !== t) return false;
                  if (!q) return true;
                  var hay = [p.title, p.content, p.notes].join(' ').toLowerCase();
                  return hay.indexOf(q) >= 0;
                });

                if (filtered.length === 0) {
                  listEl.innerHTML = '<div class="empty-state">' +
                    (state.prompts.length === 0
                      ? '<p>No prompts yet. Click <strong>+ Add Prompt</strong> to create your first prompt.</p>'
                      : '<p>No prompts match your current search or filter.</p>') +
                    '</div>';
                  return;
                }

                listEl.innerHTML = filtered.map(function (entry) {
                  var p = entry.prompt;
                  var idx = entry.index;
                  var ts = formatTimestamp(p.timestamp_seconds);
                  var badgeClass = p.prompt_type === 'image' ? 'badge badge-image' : 'badge badge-text';
                  var cardClass = p.prompt_type === 'image' ? 'prompt-card type-image' : 'prompt-card type-text';
                  var tsHtml = ts
                    ? '<a class="timestamp-chip" href="' + escapeHtml(youtubeTimestampUrl(p.timestamp_seconds)) + '" target="_blank" rel="noopener noreferrer">▶ ' + escapeHtml(ts) + '</a>'
                    : '';
                  var contentHtml = '';
                  if (p.content) {
                    contentHtml = p.prompt_type === 'text'
                      ? '<pre class="prompt-content">' + escapeHtml(p.content) + '</pre>'
                      : '<div class="prompt-prose">' + escapeHtml(p.content) + '</div>';
                  }
                  var imageHtml = p.image_url
                    ? '<a href="' + escapeHtml(p.image_url) + '" target="_blank" rel="noopener noreferrer"><img class="prompt-image-preview" src="' + escapeHtml(p.image_url) + '" alt="' + escapeHtml(p.title) + '"></a>'
                    : '';
                  var notesHtml = p.notes
                    ? '<div class="prompt-notes"><strong>Note:</strong> ' + escapeHtml(p.notes) + '</div>'
                    : '';
                  var copyBtn = p.content
                    ? '<button type="button" class="btn btn-xs" data-action="copy" data-index="' + idx + '">Copy</button>'
                    : '';

                  return '<article class="' + cardClass + '">' +
                    '<div class="prompt-card-header">' +
                      '<div class="prompt-title-group">' +
                        '<span class="mono">#' + escapeHtml(p.position) + '</span>' +
                        '<span class="' + badgeClass + '">' + escapeHtml(p.prompt_type) + '</span>' +
                        '<span>' + escapeHtml(p.title) + '</span>' +
                        tsHtml +
                      '</div>' +
                      '<div class="card-actions">' +
                        copyBtn +
                        '<button type="button" class="btn btn-xs" data-action="edit" data-index="' + idx + '">Edit</button>' +
                        '<button type="button" class="btn btn-xs" data-action="up" data-index="' + idx + '"' + (idx === 0 ? ' disabled' : '') + ' title="Move Up">↑</button>' +
                        '<button type="button" class="btn btn-xs" data-action="down" data-index="' + idx + '"' + (idx === state.prompts.length - 1 ? ' disabled' : '') + ' title="Move Down">↓</button>' +
                        '<button type="button" class="btn btn-xs btn-danger" data-action="delete" data-index="' + idx + '">Delete</button>' +
                      '</div>' +
                    '</div>' +
                    contentHtml +
                    imageHtml +
                    notesHtml +
                  '</article>';
                }).join('');
              }

              function fallbackCopy(text) {
                var ta = document.createElement('textarea');
                ta.value = text;
                ta.setAttribute('readonly', '');
                ta.style.position = 'fixed';
                ta.style.top = '-9999px';
                document.body.appendChild(ta);
                ta.select();
                var ok = false;
                try { ok = document.execCommand('copy'); } catch (e) { ok = false; }
                document.body.removeChild(ta);
                return ok;
              }

              function copyPrompt(idx) {
                var p = state.prompts[idx];
                if (!p || !p.content) return;
                if (navigator.clipboard && navigator.clipboard.writeText) {
                  navigator.clipboard.writeText(p.content).then(function () {
                    showToast('Copied "' + p.title + '"');
                  }).catch(function () {
                    showToast(fallbackCopy(p.content) ? 'Copied "' + p.title + '"' : 'Copy failed');
                  });
                } else {
                  showToast(fallbackCopy(p.content) ? 'Copied "' + p.title + '"' : 'Copy failed');
                }
              }

              function openModal(idx) {
                var modal = document.getElementById('editor-modal');
                var titleEl = document.getElementById('modal-title');
                document.getElementById('edit-index').value = String(idx);

                if (idx >= 0 && state.prompts[idx]) {
                  var p = state.prompts[idx];
                  titleEl.textContent = 'Edit Prompt #' + p.position;
                  document.getElementById('field-title').value = p.title;
                  document.getElementById('field-type').value = p.prompt_type;
                  document.getElementById('field-position').value = p.position;
                  document.getElementById('field-timestamp').value = formatTimestamp(p.timestamp_seconds) || '';
                  document.getElementById('field-image-url').value = p.image_url || '';
                  document.getElementById('field-content').value = p.content || '';
                  document.getElementById('field-notes').value = p.notes || '';
                } else {
                  titleEl.textContent = 'Add New Prompt';
                  document.getElementById('field-title').value = '';
                  document.getElementById('field-type').value = 'text';
                  document.getElementById('field-position').value = state.prompts.length + 1;
                  document.getElementById('field-timestamp').value = '';
                  document.getElementById('field-image-url').value = '';
                  document.getElementById('field-content').value = '';
                  document.getElementById('field-notes').value = '';
                }

                modal.classList.add('open');
                document.getElementById('field-title').focus();
              }

              function closeModal() {
                document.getElementById('editor-modal').classList.remove('open');
              }

              function safeJsonForScript(obj) {
                return JSON.stringify(obj)
                  .replace(/<\\//g, '<\\\\/')
                  .replace(/\\u2028/g, '\\\\u2028')
                  .replace(/\\u2029/g, '\\\\u2029');
              }

              function downloadBlob(content, mime, filename) {
                var blob = new Blob([content], { type: mime });
                var url = URL.createObjectURL(blob);
                var a = document.createElement('a');
                a.href = url;
                a.download = filename;
                document.body.appendChild(a);
                a.click();
                document.body.removeChild(a);
                setTimeout(function () { URL.revokeObjectURL(url); }, 1000);
              }

              function saveUpdatedHtml() {
                var updatedPayload = clone(originalPayload);
                updatedPayload.video = clone(video);
                updatedPayload.video.exported_at = new Date().toISOString();
                updatedPayload.prompts = clone(state.prompts);

                var docClone = document.documentElement.cloneNode(true);
                var clonedList = docClone.querySelector('#prompt-list');
                if (clonedList) clonedList.innerHTML = '';
                var clonedHeader = docClone.querySelector('#video-header');
                if (clonedHeader) clonedHeader.innerHTML = '';
                var clonedModal = docClone.querySelector('#editor-modal');
                if (clonedModal) clonedModal.classList.remove('open');
                var clonedToast = docClone.querySelector('#toast');
                if (clonedToast) {
                  clonedToast.classList.remove('show');
                  clonedToast.textContent = '';
                }
                var clonedData = docClone.querySelector('#prompts-data');
                if (clonedData) {
                  clonedData.textContent = safeJsonForScript(updatedPayload);
                }

                var htmlString = '<!DOCTYPE html>\\n' + docClone.outerHTML;
                var filename = 'PROMPTS - ' + (video.youtube_video_id || 'video') + '.html';
                downloadBlob(htmlString, 'text/html;charset=utf-8', filename);

                originalPayload = updatedPayload;
                state.dirty = false;
                clearDraft();
                renderHeader();
                showToast('Downloaded ' + filename);
              }

              function exportJson() {
                var payload = clone(originalPayload);
                payload.video = clone(video);
                payload.video.exported_at = new Date().toISOString();
                payload.prompts = clone(state.prompts);
                var filename = 'PROMPTS - ' + (video.youtube_video_id || 'video') + '.json';
                downloadBlob(JSON.stringify(payload, null, 2), 'application/json;charset=utf-8', filename);
                showToast('Exported ' + filename);
              }

              document.getElementById('search-input').addEventListener('input', function (e) {
                state.search = e.target.value;
                renderPrompts();
              });

              document.getElementById('type-filter').addEventListener('change', function (e) {
                state.typeFilter = e.target.value;
                renderPrompts();
              });

              document.getElementById('btn-add').addEventListener('click', function () {
                openModal(-1);
              });

              document.getElementById('btn-save-html').addEventListener('click', saveUpdatedHtml);
              document.getElementById('btn-export-json').addEventListener('click', exportJson);

              document.getElementById('btn-reset').addEventListener('click', function () {
                if (!confirm('Discard any unsaved browser edits and restore the prompts embedded in this HTML file?')) return;
                clearDraft();
                state.prompts = normalizePrompts(originalPayload.prompts || []);
                state.dirty = false;
                renderPrompts();
                showToast('Restored embedded prompts');
              });

              document.getElementById('btn-modal-close').addEventListener('click', closeModal);
              document.getElementById('btn-cancel-edit').addEventListener('click', closeModal);
              document.getElementById('editor-modal').addEventListener('click', function (e) {
                if (e.target.id === 'editor-modal') closeModal();
              });

              document.getElementById('prompt-form').addEventListener('submit', function (e) {
                e.preventDefault();
                var tsRaw = document.getElementById('field-timestamp').value;
                var tsVal = parseTimestamp(tsRaw);
                if (tsVal === undefined) {
                  alert('Timestamp must be seconds or mm:ss (e.g. 1:45 or 105).');
                  return;
                }

                var entry = {
                  title: document.getElementById('field-title').value.trim(),
                  prompt_type: document.getElementById('field-type').value === 'image' ? 'image' : 'text',
                  position: Math.max(1, parseInt(document.getElementById('field-position').value, 10) || 1),
                  timestamp_seconds: tsVal,
                  image_url: document.getElementById('field-image-url').value.trim(),
                  content: document.getElementById('field-content').value,
                  notes: document.getElementById('field-notes').value.trim()
                };

                if (!entry.title) {
                  alert('Title is required.');
                  return;
                }

                var idx = parseInt(document.getElementById('edit-index').value, 10);
                if (idx >= 0 && state.prompts[idx]) {
                  state.prompts[idx] = entry;
                } else {
                  state.prompts.push(entry);
                }

                state.prompts.sort(function (a, b) { return a.position - b.position; });
                reindexPositions();
                state.dirty = true;
                saveDraft();
                closeModal();
                renderPrompts();
                showToast(idx >= 0 ? 'Prompt updated' : 'Prompt added');
              });

              document.getElementById('prompt-list').addEventListener('click', function (e) {
                var btn = e.target.closest('button[data-action]');
                if (!btn) return;
                var action = btn.getAttribute('data-action');
                var idx = parseInt(btn.getAttribute('data-index'), 10);
                if (isNaN(idx) || !state.prompts[idx]) return;

                if (action === 'copy') {
                  copyPrompt(idx);
                } else if (action === 'edit') {
                  openModal(idx);
                } else if (action === 'up' && idx > 0) {
                  var prev = state.prompts[idx - 1];
                  state.prompts[idx - 1] = state.prompts[idx];
                  state.prompts[idx] = prev;
                  reindexPositions();
                  state.dirty = true;
                  saveDraft();
                  renderPrompts();
                } else if (action === 'down' && idx < state.prompts.length - 1) {
                  var next = state.prompts[idx + 1];
                  state.prompts[idx + 1] = state.prompts[idx];
                  state.prompts[idx] = next;
                  reindexPositions();
                  state.dirty = true;
                  saveDraft();
                  renderPrompts();
                } else if (action === 'delete') {
                  if (!confirm('Delete "' + state.prompts[idx].title + '"?')) return;
                  state.prompts.splice(idx, 1);
                  reindexPositions();
                  state.dirty = true;
                  saveDraft();
                  renderPrompts();
                  showToast('Prompt deleted');
                }
              });

              document.addEventListener('keydown', function (e) {
                if (e.key === 'Escape') closeModal();
              });

              loadDraft();
              renderPrompts();
            })();
          </script>
        </body>
        </html>
      HTML
    end

    private

    def build_payload
      {
        video: {
          id: @video.id,
          youtube_video_id: @video.youtube_video_id,
          title: @video.title,
          url: @video.url,
          channel_name: @video.channel&.name,
          channel_handle: @video.channel&.handle,
          category_name: @video.category&.name,
          thumbnail_url: @video.thumbnail_url,
          exported_at: Time.current.iso8601
        },
        prompts: @video.prompts.map do |prompt|
          {
            position: prompt.position,
            prompt_type: prompt.prompt_type,
            title: prompt.title,
            content: prompt.content,
            timestamp_seconds: prompt.timestamp_seconds,
            image_url: prompt.image_url,
            notes: prompt.notes
          }
        end
      }
    end

    def escape_json_for_script(json_str)
      json_str
        .gsub('</', '<\/')
        .gsub("\u2028", '\\u2028')
        .gsub("\u2029", '\\u2029')
    end
  end
end
