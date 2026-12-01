export const CONSENT_TREE_ATTRIBUTE = 'data-consent-tree';
export const CONSENT_OWNER_ATTRIBUTE = 'data-consent-owner';
export const CONSENT_CHOOSE_ATTRIBUTE = 'data-consent-choose';
export const CONSENT_PICKER_ATTRIBUTE = 'data-consent-picker';
export const CONSENT_WORKSPACE_ATTRIBUTE = 'data-consent-workspace';
export const CONSENT_PROJECT_ATTRIBUTE = 'data-consent-project';
export const CONSENT_GROUP_ATTRIBUTE = 'data-consent-group';
export const CONSENT_PROJECTS_ATTRIBUTE = 'data-consent-projects';
export const CONSENT_TOGGLE_ATTRIBUTE = 'data-consent-toggle';
export const CONSENT_TOGGLE_TEXT_ATTRIBUTE = 'data-consent-toggle-text';
export const CONSENT_SELECT_ALL_ATTRIBUTE = 'data-consent-select-all';
export const CONSENT_SELECT_ALL_ROW_ATTRIBUTE = 'data-consent-select-all-row';
export const CONSENT_SUMMARY_ATTRIBUTE = 'data-consent-summary';
export const CONSENT_STATE_ATTRIBUTE = 'data-state';
export const CONSENT_WORKSPACE_ID_ATTRIBUTE = 'data-workspace-id';
export const CONSENT_SHOW_LABEL_ATTRIBUTE = 'data-show-label';
export const CONSENT_HIDE_LABEL_ATTRIBUTE = 'data-hide-label';
export const CONSENT_WORDS_ATTRIBUTE = 'data-words';
export const CONSENT_COUNT_SLOT = '{{count}}';
export const CONSENT_WORKSPACES_SLOT = '{{workspaces}}';
export const CONSENT_PROJECTS_SLOT = '{{projects}}';

export enum ConsentState {
  None = 'none',
  Selection = 'selection',
  Account = 'account',
}

export const CONSENT_SCRIPT = `{
  const summary = document.querySelector('[${CONSENT_SUMMARY_ATTRIBUTE}]');
  if (summary !== null) {
    const form = summary.closest('form');
    const ownerBox = form.querySelector('[${CONSENT_OWNER_ATTRIBUTE}]');
    const chooseButton = form.querySelector('[${CONSENT_CHOOSE_ATTRIBUTE}]');
    const picker = form.querySelector('[${CONSENT_PICKER_ATTRIBUTE}]');
    const selectAll = form.querySelector('[${CONSENT_SELECT_ALL_ATTRIBUTE}]');
    const workspaceBoxes = [...form.querySelectorAll('[${CONSENT_WORKSPACE_ATTRIBUTE}]')];
    const projectBoxes = [...form.querySelectorAll('[${CONSENT_PROJECT_ATTRIBUTE}]')];
    const selectionBoxes = [...workspaceBoxes, ...projectBoxes];
    const words = JSON.parse(summary.getAttribute('${CONSENT_WORDS_ATTRIBUTE}'));
    const countOf = (one, many, count) => (count === 1 ? one : many).replace('${CONSENT_COUNT_SLOT}', String(count));
    const projectsOf = (workspaceBox) =>
      projectBoxes.filter((projectBox) => projectBox.getAttribute('${CONSENT_WORKSPACE_ID_ATTRIBUTE}') === workspaceBox.getAttribute('${CONSENT_WORKSPACE_ID_ATTRIBUTE}'));
    const isAccountChosen = () => ownerBox !== null && ownerBox.checked;
    const hasSelection = () => selectionBoxes.some((box) => box.checked);
    const setWorkspace = (workspaceBox, isChecked) => {
      workspaceBox.checked = isChecked;
      projectsOf(workspaceBox).forEach((projectBox) => {
        projectBox.checked = isChecked;
        projectBox.disabled = isChecked;
      });
    };
    const clearSelection = () => {
      workspaceBoxes.forEach((workspaceBox) => setWorkspace(workspaceBox, false));
      projectBoxes.forEach((projectBox) => {
        projectBox.checked = false;
      });
    };
    const setChoosing = (isChoosing) => {
      if (chooseButton === null) return;
      chooseButton.setAttribute('aria-pressed', String(isChoosing));
      picker.hidden = !isChoosing;
    };
    const summaryText = () => {
      const workspaces = workspaceBoxes.filter((box) => box.checked).length;
      const projects = projectBoxes.filter((box) => box.checked && !box.disabled).length;
      if (isAccountChosen()) return words.account;
      if (workspaces === 0 && projects === 0) return words.none;
      const workspaceText = countOf(words.workspaceOne, words.workspaceMany, workspaces);
      const projectText = countOf(words.projectOne, words.projectMany, projects);
      if (projects === 0) return workspaceText;
      if (workspaces === 0) return projectText;
      return words.both.replace('${CONSENT_WORKSPACES_SLOT}', workspaceText).replace('${CONSENT_PROJECTS_SLOT}', projectText);
    };
    const stateOf = () => {
      if (isAccountChosen()) return '${ConsentState.Account}';
      if (hasSelection()) return '${ConsentState.Selection}';
      return '${ConsentState.None}';
    };
    const refresh = () => {
      workspaceBoxes.forEach((workspaceBox) => {
        workspaceBox.indeterminate = !workspaceBox.checked && projectsOf(workspaceBox).some((projectBox) => projectBox.checked);
      });
      if (selectAll !== null) {
        selectAll.checked = workspaceBoxes.every((box) => box.checked);
        selectAll.indeterminate = !selectAll.checked && hasSelection();
      }
      summary.textContent = summaryText();
      summary.setAttribute('${CONSENT_STATE_ATTRIBUTE}', stateOf());
    };
    form.addEventListener('change', (event) => {
      const box = event.target;
      const isAccountTick = box === ownerBox && ownerBox.checked;
      if (isAccountTick) clearSelection();
      if (isAccountTick) setChoosing(false);
      if (box === selectAll) workspaceBoxes.forEach((workspaceBox) => setWorkspace(workspaceBox, selectAll.checked));
      if (workspaceBoxes.includes(box)) setWorkspace(box, box.checked);
      const isSelectionTick = box !== ownerBox && box.checked;
      if (isSelectionTick && ownerBox !== null) ownerBox.checked = false;
      refresh();
    });
    form.querySelectorAll('[${CONSENT_GROUP_ATTRIBUTE}]').forEach((group) => {
      const toggle = group.querySelector('[${CONSENT_TOGGLE_ATTRIBUTE}]');
      const toggleText = toggle.querySelector('[${CONSENT_TOGGLE_TEXT_ATTRIBUTE}]');
      const projects = group.querySelector('[${CONSENT_PROJECTS_ATTRIBUTE}]');
      const show = (isOpen) => {
        projects.hidden = !isOpen;
        toggle.setAttribute('aria-expanded', String(isOpen));
        toggleText.textContent = toggle.getAttribute(isOpen ? '${CONSENT_HIDE_LABEL_ATTRIBUTE}' : '${CONSENT_SHOW_LABEL_ATTRIBUTE}');
      };
      toggle.hidden = false;
      toggle.addEventListener('click', () => show(projects.hidden));
      show([...projects.querySelectorAll('input')].some((box) => box.checked && !box.disabled));
    });
    workspaceBoxes.filter((box) => box.checked).forEach((box) => setWorkspace(box, true));
    if (chooseButton !== null) {
      chooseButton.addEventListener('click', () => {
        const isChoosing = chooseButton.getAttribute('aria-pressed') !== 'true';
        if (isChoosing) ownerBox.checked = false;
        if (!isChoosing) clearSelection();
        setChoosing(isChoosing);
        refresh();
      });
      chooseButton.hidden = false;
      setChoosing(hasSelection());
    }
    if (selectAll !== null) form.querySelector('[${CONSENT_SELECT_ALL_ROW_ATTRIBUTE}]').hidden = false;
    summary.hidden = false;
    refresh();
  }
}`;
